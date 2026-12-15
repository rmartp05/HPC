#!/bin/bash
#SBATCH --job-name=01hola.c   # Name of the job to be sent
#SBATCH --output=mpi_job_%A_%a.out  # Output filename
#SBATCH --error=mpi_job_%A_%a.err  # Error filename
#SBATCH --partition=formacion   # Partition where the Jobs are sent
#SBATCH --account=ule_formacion_11   # Account to charge the job 
#SBATCH --qos=formacion    # QOS to lanch this partition
#SBATCH --time=00:15:00    # Estimated maximum time for the job
#SBATCH --ntasks-per-node=16 # Number of task per node (16 maximum)
#SBATCH --cpus-per-task=1  # Number of cpus per task
#SBATCH --nodes=2          # Number of nodes
#SBATCH --ntasks=16        # Number of tasks
#SBATCH --mail-user=mi-email@mail.es # Mail to receive info (start/cancel/end
#SBATCH --mail-type=ALL    # We want to receive all the alerts
module use /soft/calendula/cascadelake/centos7/EB/modules/all/
module use /soft/calendula/cascadelake/centos7/modules/
srun –-mpi=pmix ./program_name  # Calling to our MPI program