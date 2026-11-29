# Auto-Adaptive Pop-Art Image Filter (MATLAB)
A Digital Signal Processing (DSP) pipeline in MATLAB that transforms standard photographs into comic-book / pop-art illustrations automatically—adapting edge detection and colour banding to each photo without manual threshold tweaking.

## Overview
Traditional comic-style filters rely on hardcoded edge and brightness thresholds that break across different lighting conditions. This script analyses each image's local contrast, gradient distribution, and luminance histogram to calculate optimal parameters automatically.

## DSP Pipeline
### 1. Pre-Processing & Contrast Normalisation
