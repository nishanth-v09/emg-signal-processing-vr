Real-Time Electromyography Signal Processing for Forearms and Triceps Muscle-Controlled Virtual-Reality Basketball Throwing Simulation
========================================================

Overview
--------
Real-time and offline signal-processing pipeline (ES-244) converting two-channel
triceps surface EMG (1000 Hz) into basketball throw triggers for a Unity VR game.

Repository Structure
--------------------
data/       Raw and processed 2-channel EMG datasets (Git LFS)
python/     Real-time causal filtering, 150 ms RMS envelope, and throw detection
matlab/     Offline preprocessing, spectral analysis, 200 ms RMS, and validation
simulink/   Simulink block models (.slx)
figures/    Signal filtering, RMS envelope, and cross-validation plots
docs/       Final merged group project report (.pdf)

Signal-Processing Pipeline
--------------------------
1. Centering: DC baseline offset removal
2. Bandpass Filter: 4th-order Butterworth (20-450 Hz) to remove motion artifacts
3. Notch Filter: 2nd-order IIR (50 Hz) to suppress power-line interference
4. Envelope & Trigger: Rolling RMS envelope (150 ms Python / 200 ms MATLAB) with
   adaptive dynamic thresholding for throw detection

Quick Start
-----------
1. Pull large CSV datasets via Git LFS:
   git lfs install && git lfs pull

2. Install Python dependencies:
   pip install -r requirements.txt

3. Run the Python throw-detection pipeline:
   python python/analysis.py

4. Or execute the MATLAB scripts in matlab/ sequentially (ensure CSV paths
   point to data/Nishant_data.csv).