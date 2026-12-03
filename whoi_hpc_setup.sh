#!/bin/bash
# whoi_hpc_setup.sh: installs everything the workshop notebooks need on Hydra.
#
# Run it on Hydra, from inside the cloned PO_HPC_Workshop folder:
#   cd ~/PO_HPC_Workshop
#   sh whoi_hpc_setup.sh
#
# Steps:
#   0. Stops if you are not inside the PO_HPC_Workshop folder.
#   1. Uses the mamba or conda you already have. If you have neither, installs
#      Miniforge into ~/miniforge3.
#   2. Creates the hpc_tutorial environment from environment.yml.
#   3. Registers hpc_tutorial as a Jupyter kernel.
#   4. Writes Dask's default cluster settings to ~/.config/dask/jobqueue.yaml.
#   5. Copies the Dask dashboard setting to ~/.config/dask/.
#
# Running it again is safe. It reuses your mamba or conda and rebuilds the environment.

# Stop at the first command that fails.
set -e

# ---- Step 0: check the folder -------------------------------------------------
# The script reads environment.yml and dask_config/ from the current folder.
if [ "$(basename "$PWD")" != "PO_HPC_Workshop" ] || [ ! -f environment.yml ]; then
    echo "WARNING: run this script from inside the cloned PO_HPC_Workshop folder." >&2
    echo "You are currently in: $PWD" >&2
    echo "Either navigate to the folder:   cd ~/PO_HPC_Workshop" >&2
    echo "or, if your clone has a different name, rename it:   mv <your-folder-name> PO_HPC_Workshop" >&2
    echo "Nothing was installed." >&2
    exit 1
fi

# ---- Step 1: find mamba or conda, or install Miniforge ------------------------
# PACKAGE_MANAGER holds the command (mamba or conda) used in steps 2-4.
# mamba is preferred because it is faster.
if command -v mamba >/dev/null 2>&1; then
    PACKAGE_MANAGER=mamba
    echo "Found mamba at $(command -v mamba). Skipping the Miniforge install."
elif command -v conda >/dev/null 2>&1; then
    PACKAGE_MANAGER=conda
    echo "Found conda at $(command -v conda) (no mamba). Skipping the Miniforge install."
else
    # -b installs without prompts. conda init adds conda to your ~/.bashrc.
    echo "No mamba or conda found. Installing Miniforge into ~/miniforge3."
    INSTALLER=Miniforge3-$(uname)-$(uname -m).sh
    curl -L -o "/tmp/$INSTALLER" "https://github.com/conda-forge/miniforge/releases/latest/download/$INSTALLER"
    bash "/tmp/$INSTALLER" -b -p ~/miniforge3
    rm "/tmp/$INSTALLER"
    ~/miniforge3/bin/conda init bash
    export PATH=~/miniforge3/bin:$PATH
    PACKAGE_MANAGER=mamba
fi

# ---- Step 2: create the environment -------------------------------------------
# -y replaces an existing hpc_tutorial environment without asking.
$PACKAGE_MANAGER env create -y -f environment.yml

# ---- Step 3: register the Jupyter kernel --------------------------------------
# "run -n" executes a command inside hpc_tutorial without activating it.
$PACKAGE_MANAGER run -n hpc_tutorial python -m ipykernel install --user --name hpc_tutorial --display-name hpc_tutorial

# ---- Step 4: write Dask's default cluster settings ----------------------------
# Importing dask_jobqueue creates ~/.config/dask/jobqueue.yaml.
$PACKAGE_MANAGER run -n hpc_tutorial python -c "import dask_jobqueue"

# ---- Step 5: add the Dask dashboard setting -----------------------------------
# Points the Dask dashboard link at Jupyter's proxy, so the dashboard opens
# through the same tunnel as JupyterLab. Dask recommends a separate file for
# custom settings: https://jobqueue.dask.org/en/latest/clusters-configuration-setup.html
mkdir -p ~/.config/dask
cp dask_config/distributed_dashboard.yaml ~/.config/dask/distributed_dashboard.yaml

echo "Setup finished. Log out and back in (or run: source ~/.bashrc), then run: conda activate hpc_tutorial"
