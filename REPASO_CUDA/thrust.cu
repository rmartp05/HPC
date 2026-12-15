#include <stdio.h>
#include <thrust/host_vector.h>
#include <thrust/device_vector.h>
#include <thrust/reduce.h>

int main(void) {
    int N = 100;

    // 1. Crea un thrust::host_vector<int> llamado h_vec de tamaño N
    thrust::host_vector<int> h_vec(N);

    for (int i = 0; i < N; i++) {
        h_vec[i] = 1;
    }

    // 2. Crea un thrust::device_vector<int> llamado d_vec y cópiale h_vec usando '='
        thrust::device_vector<int> d_vec = h_vec;

    // 3. Suma todos los elementos de d_vec con thrust::reduce(d_vec.begin(), d_vec.end())
    //    y guárdalo en 'int suma_total'
    int suma_total = thrust::reduce(d_vec.begin(), d_vec.end());

    printf("Suma total = %d (debe dar 100)\n", suma_total);
    return 0;
}