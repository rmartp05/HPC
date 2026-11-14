#!/bin/bash
#SBATCH --constraint="gpu_a100"
#SBATCH --job-name=cuda_job        # Nombre del trabajo
#SBATCH --output=cuda_job_%j.out   # Archivo de salida (%j se reemplaza por el ID del trabajo)
#SBATCH --error=cuda_job_%j.err    # Archivo de errores
#SBATCH --partition=formacion      # Partición asignada
#SBATCH --qos=formacion            # Calidad de servicio (QOS)
#SBATCH --time=00:15:00            # Tiempo máximo estimado (HH:MM:SS)
#SBATCH --nodes=2                  # Número de nodos
#SBATCH --gres=gpu:1               # Número de GPUs por nodo
#SBATCH --mail-user=rmartp05@estudiantes.unileon.es # Correo para recibir avisos
#SBATCH --mail-type=ALL            # Recibir todas las alertas (inicio, fin, fallo)

# Carga de módulos y ejecución
module load CUDA/12.1.1
srun ./output
