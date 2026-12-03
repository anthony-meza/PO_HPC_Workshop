# WHOI Physical Oceanography HPC Workshop

This repository holds the materials from a workshop on parallel and distributed data analysis on WHOI's (Woods Hole Oceanographic Institution) high-performance computing cluster. It covers Dask, xarray, and requesting resources on the cluster and on your local machine.

The workshop was held on October 3, 2024, and was co-taught by Katy Abbott and Anthony Meza. It originally ran on the Poseidon cluster, and the materials have since been updated for Hydra.

- Workshop schedule: https://docs.google.com/document/d/1vHl_ZYNNWhaYK6h4Y93NFcOhk0zmLGbmzrVpsnM5Zi8/edit?usp=sharing
- Slides: https://docs.google.com/presentation/d/18fEL94cLxcA-prOxSrREmxWVYxIGuB8MrO2ymTiV2Sc/edit?usp=sharing

## Overview, goals and prerequisites

The workshop assumes familiarity with basic programming concepts, including variables, boolean operators, loops, lists, dictionaries, conditionals and functions. It uses **Python**. If you need to brush up on these concepts, the WHOI Python Carpentries workshop website is a good place to start.

The goal is to introduce plotting and processing geophysical data stored in tabular (e.g. CSV) or hierarchical (e.g. netCDF) formats. In particular, the materials cover:

- Using Dask for parallel computing
- Using xarray to handle multi-dimensional arrays
- Requesting resources on the Hydra cluster
- Setting up your local machine to work with Hydra

### Why Python for distributed computing?
Python is not the only language with distributed computing tools. In our experience, though, Python has the most mature and accessible tools for exploring and visualizing large datasets _in the climate sciences_. MATLAB, Julia and R offer similar tools for geospatial data, but none are as complete as those in Python. Many scientific analysis codes are now written entirely in Python, so we hope that understanding the basic building blocks of these codes will be worthwhile!

## What's in this repository

| Path | Contents |
|---|---|
| `workshop_examples/01_sst_trends.ipynb` | xarray basics: SST climatology, anomalies and linear trends |
| `workshop_examples/02_era5_wind_pressure.ipynb` | Starting a Dask cluster on Hydra and correlating ERA5 wind speed with surface pressure |
| `workshop_examples/*_exercise.ipynb` | The same two notebooks with blanks for you to fill in |
| `examples/` | Extra examples: animations, band-pass filtering, ocean basin masks, regridding and seawater density |
| `data/` | The SST dataset used in the first notebook |
| `environment.yml` | The Python environment for all notebooks |
| `whoi_hpc_setup.sh` | Creates the `hpc_tutorial` environment on Hydra (installs Miniforge only if you have no conda or mamba) |
| `run_jupyter_on_whoi_hpc.sh` | Batch script that starts JupyterLab on a Hydra compute node |
| `dask_config/` | Dask dashboard setting that the setup script copies to `~/.config/dask/` |
| `quick_login.sh` | Stops ssh from asking for your password at every login. Run it on your Mac or Linux laptop: `bash quick_login.sh your.username` |
| `resources.md` | Tips and links for tmux, Slurm, HPC, xarray and Dask |

## Table of contents

1. [Setting up on Hydra](#setting-up-on-hydra)
2. [Running the notebooks](#running-the-notebooks)
   - [Running a remote Jupyter notebook on Hydra](#running-a-remote-jupyter-notebook-on-hydra)
   - [Running the notebooks on your own computer](#running-the-notebooks-on-your-own-computer)

## Setting up on Hydra

The setup script creates an environment called `hpc_tutorial` with every package the notebooks need. It uses the `mamba` or `conda` you already have, and installs Miniforge only if you have neither. It also registers the environment as a Jupyter kernel and adds a Dask configuration file for the dashboard.

1. Log in to Hydra from Terminal (Mac/Linux) or PowerShell (Windows), replacing `username` with your WHOI username:

   ```bash
   ssh username@hydra.whoi.edu
   ```

2. Clone this repository into your home directory and move into it. This copies the scripts, notebooks and data to Hydra.

   ```bash
   cd ~
   git clone -b main https://github.com/anthony-meza/PO_HPC_Workshop.git
   cd PO_HPC_Workshop
   ```

3. Run the setup script. The installation takes several minutes.

   ```bash
   sh whoi_hpc_setup.sh
   ```

4. Load the new shell settings and activate the environment. If both commands run without errors, the installation worked.

   ```bash
   source ~/.bashrc
   conda activate hpc_tutorial
   ```

## Running the notebooks

You can run the notebooks on Hydra through JupyterLab, or on your own computer.

### Running a remote Jupyter notebook on Hydra

To use a Jupyter notebook running on Hydra, you start JupyterLab on a compute node with a batch job, then create an SSH tunnel from your own computer to that node. The steps differ for Mac/Linux and Windows.

First, on Hydra, open `run_jupyter_on_whoi_hpc.sh` in the cloned repository with a text editor and change `--mail-user=user@whoi.edu` to your own email address. JupyterLab starts in the folder you submit the job from, so submit it from the repository folder to see the notebooks.

#### On Mac/Linux

1. On Hydra, submit the batch script from the repository folder:

   ```bash
   cd ~/PO_HPC_Workshop
   sbatch run_jupyter_on_whoi_hpc.sh
   ```

2. The job writes its output to `log-jupyter-<jobid>.log` in the repository folder. To find the job ID, list your jobs in the queue:

   ```bash
   squeue -u $USER
   ```

   Any errors are also written to this log.

3. Open the log and copy the line that looks like this. It contains the port JupyterLab is running on and the Hydra node it is using:

   ```bash
   ssh -N -f -L <port>:<node>:<port> username@hydra.whoi.edu
   ```

   Paste it into a new terminal window on your own computer and run it. See [this screenshot](assets/jupyter_screenshot.jpg) for an example.

4. In the same log, find the URL that begins with `http://127.0.0.1:<port>`. Paste it into a browser on your own computer, and JupyterLab should open.

#### On Windows

1. Download and install [PuTTY](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html).
2. On Hydra, submit the batch script from the repository folder:

   ```bash
   cd ~/PO_HPC_Workshop
   sbatch run_jupyter_on_whoi_hpc.sh
   ```

3. The job writes its output to `log-jupyter-<jobid>.log` in the repository folder. To find the job ID, list your jobs in the queue:

   ```bash
   squeue -u $USER
   ```

   Any errors are also written to this log.

4. Use the node and port listed in the log to set up an SSH tunnel in PuTTY. See [this screenshot](assets/jupyter_windows_screenshot.jpg) for an example.
5. Start the tunnel by clicking **Open** in PuTTY.
6. In the log, find the URL that begins with `http://127.0.0.1:<port>`. Paste it into a browser on your own computer, and JupyterLab should open.

In JupyterLab, choose the `hpc_tutorial` kernel when you open a notebook.

### Running the notebooks on your own computer

With [Miniforge](https://github.com/conda-forge/miniforge) installed, create the same environment locally from the repository folder:

```bash
mamba env create -f environment.yml
conda activate hpc_tutorial
jupyter lab
```

`01_sst_trends.ipynb`, `examples/ocean_basin_masks.ipynb` and `examples/regridding_era5.ipynb` run on any computer with internet access. The other notebooks either start a Dask cluster on Hydra or read ERA5 and GLORYS files from `/proj`, so they need Hydra.
