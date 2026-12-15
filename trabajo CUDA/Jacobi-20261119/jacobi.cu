#include <cmath>
#include <iostream>
#include <cstdio>
#include <cstring>

#include "nvtx_macros.h"

#define CUDA_CALL( call )                                                                                          \
{                                                                                                                  \
  cudaError_t err = call;                                                                                          \
  if ( cudaSuccess != err)                                                                                         \
    fprintf(stderr, "CUDA error for %s in %d of %s : %s.\n", #call , __LINE__ , __FILE__ ,cudaGetErrorString(err));\
}

const float PI = 2.0f*std::asin(1.0f);

__global__ void jacobi_iteration(float       * __restrict__ const a_new,
                                 float const * __restrict__ const a,
                                 const int nx,
                                 const int ny,
                                 const float weight)
{
    for(int iy  = 1+blockIdx.y*blockDim.y+threadIdx.y;
            iy  < (ny-1);
            iy += gridDim.y*blockDim.y)
    {
        for(int ix  = 1+blockIdx.x*blockDim.x+threadIdx.x;
                ix  < (nx-1);
                ix += gridDim.x*blockDim.x)
        {
            const float a_new_val = 0.25f* ( a[(iy+0)*nx+(ix+1)]+a[(iy+0)*nx+(ix-1)]
                                           + a[(iy+1)*nx+(ix+0)]+a[(iy-1)*nx+(ix+0)]);
            a_new[iy*nx+ix] = weight*a_new_val+(1.0f-weight)*a[iy*nx+ix];
        }
    }
}

__global__ void apply_periodic_bc(float       * __restrict__ const a,
                                  const int nx,
                                  const int ny)
{
    for(int ix  = blockIdx.x*blockDim.x+threadIdx.x;
            ix  < nx;
            ix += gridDim.x*blockDim.x)
    {
        a[     0*nx+ix]=a[(ny-2)*nx+ix];
        a[(ny-1)*nx+ix]=a[     1*nx+ix];
    }
}

void init(float * __restrict__ const a,
          float * __restrict__ const a_new,
          const int nx,
          const int ny,
          float* __restrict__ const weights,
          const int n_weights)
{
    memset(a,     0, nx*ny*sizeof(float));
    memset(a_new, 0, nx*ny*sizeof(float));
    
    // set boundary conditions
    for (int iy = 0; iy < ny; ++iy)
    {
        const float y0      = std::sin( 2.0f * PI * iy / (ny-1));
        a    [iy*nx+0]      = y0;
        a    [iy*nx+(nx-1)] = y0;
        a_new[iy*nx+0]      = y0;
        a_new[iy*nx+(nx-1)] = y0;
    }
    for (int i = 0; i < n_weights; ++i)
    {
        weights[i] = 2.0f/3.0f;
    }
}

int main()
{
    int nx = 512;
    int ny = 512;
    int n_weights = 16;
    const int iter_max = 1000;
    size_t size = (size_t)nx * ny * sizeof(float);
    
    // 1. Memoria en Host (CPU)
    float * a       = (float*)malloc(size);
    float * a_new   = (float*)malloc(size);
    float * weights = (float*)malloc(n_weights * sizeof(float));

    // 2. Memoria en Device (GPU)
    float * d_a;
    float * d_a_new;
    CUDA_CALL(cudaMalloc((void**)&d_a,     size));
    CUDA_CALL(cudaMalloc((void**)&d_a_new, size));

    init(a, a_new, nx, ny, weights, n_weights);
    
    cudaEvent_t start, stop;
    CUDA_CALL(cudaEventCreate(&start));
    CUDA_CALL(cudaEventCreate(&stop));
    
    CUDA_CALL(cudaDeviceSynchronize());
    CUDA_CALL(cudaEventRecord(start));
    
    PUSH_RANGE("while loop", 0)
    int iter = 0;
    const float weight = weights[0];

    // 3. Transferencia Host -> Device (ambas matrices tienen los bordes inicializados)
    CUDA_CALL(cudaMemcpy(d_a,     a,     size, cudaMemcpyHostToDevice));
    CUDA_CALL(cudaMemcpy(d_a_new, a_new, size, cudaMemcpyHostToDevice));

    while ( iter <= iter_max )
    {
        PUSH_RANGE("jacobi step", 1)
        // 4. Llamada al kernel con punteros de GPU
        jacobi_iteration<<<dim3(nx/32, ny/4), dim3(32, 4)>>>(d_a_new, d_a, nx, ny, weight);
        CUDA_CALL(cudaGetLastError());
#ifndef NO_SYNC
        CUDA_CALL(cudaDeviceSynchronize());
#endif
        POP_RANGE

        // 5. Intercambio de punteros de GPU (operación en CPU)
        std::swap(d_a, d_a_new);
        
        PUSH_RANGE("periodic boundary conditions", 2)
        // 6. Condiciones de contorno con puntero de GPU
        apply_periodic_bc<<<dim3(nx/128), dim3(128)>>>(d_a, nx, ny);
        CUDA_CALL(cudaGetLastError());
#ifndef NO_SYNC
        CUDA_CALL(cudaDeviceSynchronize());
#endif
        POP_RANGE
        
        if ( 0 == iter % 100 )
        {
#ifdef NO_SYNC
            CUDA_CALL(cudaDeviceSynchronize());
#endif
            std::cout << iter << std::endl;
        }
        iter++;
    }

    // 7. Transferencia Device -> Host del resultado final
    CUDA_CALL(cudaMemcpy(a, d_a, size, cudaMemcpyDeviceToHost));
    
    CUDA_CALL(cudaEventRecord(stop));
    CUDA_CALL(cudaDeviceSynchronize());
    POP_RANGE
    
    float runtime = 0.0f;
    CUDA_CALL(cudaEventElapsedTime(&runtime, start, stop));
    
    std::cout << "Runtime " << runtime/1000.0f << " seconds." << std::endl;

    cudaEventDestroy(stop);
    cudaEventDestroy(start);

    // 8. Liberación de memoria en GPU y CPU
    CUDA_CALL(cudaFree(d_a_new));
    CUDA_CALL(cudaFree(d_a));
    free(weights);
    free(a_new);
    free(a);

    cudaDeviceReset();
    
    return 0;
}