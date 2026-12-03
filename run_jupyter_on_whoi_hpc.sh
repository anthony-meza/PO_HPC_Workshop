#!/bin/bash
# run_jupyter_on_whoi_hpc.sh: starts JupyterLab on a Hydra compute node.
#
# Run it on Hydra, from the cloned PO_HPC_Workshop folder:
#   sbatch run_jupyter_on_whoi_hpc.sh
# Before the first run, change --mail-user below to your own email address.
#
# The job writes log-jupyter-<jobid>.log in the folder you submit from. That log
# holds the ssh tunnel command to run on your laptop and the URL to open in your
# browser. README.md ("Running a remote Jupyter notebook") walks through it.

# ---- Slurm job settings -------------------------------------------------------
# Slurm reads the #SBATCH lines below. Bash ignores them.
# Partition: compute. Email: when the job ends. Resources: 1 task, 10 GB of
# memory, 45 minutes. Output: log-jupyter-<jobid>.log.
#SBATCH --partition=compute
#SBATCH --mail-type=END
#SBATCH --mail-user=user@whoi.edu
#SBATCH --ntasks=1
#SBATCH --mem=10gb
#SBATCH --time=00:45:00
#SBATCH --job-name=jupyter
#SBATCH --output=log-jupyter-%j.log

# ---- Connection details -------------------------------------------------------
# Clear XDG_RUNTIME_DIR so Jupyter does not try to use a runtime folder it
# cannot write to on the compute node.
XDG_RUNTIME_DIR=""
# Random port for JupyterLab, plus the node name and your username for the tunnel.
port=$(shuf -i8000-9999 -n1)
node=$(hostname -s)
user=$(whoami)
# Cluster name. Not used below.
cluster=$(hostname -f | awk -F"." '{print $2}')

# ---- Write tunnel instructions to the log --------------------------------------
echo -e "
For more info and how to connect from windows,
see https://docs.ycrc.yale.edu/clusters-at-yale/guides/jupyter/
MacOS or linux terminal command to create your ssh tunnel
ssh -N -f -L ${port}:${node}:${port} ${user}@hydra.whoi.edu
Windows MobaXterm info
Forwarded port:same as remote port Remote server: ${node}
Remote port: ${port}
SSH server: hydra.whoi.edu
SSHlogin: $user
SSH port: 22
Use a Browser on your local machine to go to: localhost:${port} (prefix w/ https:// if using password) "

# ---- Activate the hpc_tutorial environment -------------------------------------
# Loads your shell setup so that conda activate works inside this batch job.
source ~/.bash_profile
conda activate hpc_tutorial

# ---- Start JupyterLab ----------------------------------------------------------
# Jupyter prints two URLs with an access token. The one with the node name only
# works on Hydra. On your laptop, once the tunnel is running, open the one that
# starts with http://127.0.0.1:<port>.
jupyter lab --no-browser --port=${port} --ip=${node}
