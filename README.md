# Auto-Adaptive Pop-Art Image Filter (MATLAB)
A Digital Signal Processing (DSP) pipeline in MATLAB that transforms standard photographs into comic-book / pop-art illustrations automatically—adapting edge detection and colour banding to each photo without manual threshold tweaking.

## Overview
Traditional comic-style filters rely on hardcoded edge and brightness thresholds that break across different lighting conditions. This script analyses each image's local contrast, gradient distribution, and luminance histogram to calculate optimal parameters automatically.

## DSP Pipeline
### 1. Pre-Processing & Contrast Normalisation
- Applies edge-preserving bilateral filtering (imbilatfilt) to smooth fine noise and texture while keeping major outlines sharp.
- Enhances local luminance contrast via CLAHE (adapthisteq) in the L*a*b* colour space without distorting colour boundaries.
### 2. Colour-Aware Edge Detection & Auto-Thresholding
- Computes Sobel gradients (conv2) independently across R, G, and B channels and takes the per-pixel maximum to preserve edges between similarly bright colours.
- Evaluates candidate thresholds against the gradient map to balance target ink density against contour continuity, then removes isolated speckles with bwareaopen.
### 3. Automatic Multi-Level Quantization
- Uses multi-level Otsu thresholding (multithresh) to split the image into adaptive shadow, midtone, and highlight bands, mapping them to a 3-colour pop-art palette (Dark Purple, Hot Pink, and Bright Yellow) overlaid with black outlines.
### 4. Spatial Amplitude Modulation (Halftone Pattern)
- Generates a 2D sinusoidal dot grid and modulates the automatically detected midtone regions for a classic printed comic-book texture.

## Requirements
- MATLAB
- Image Processing Toolbox (imbilatfilt, adapthisteq, rgb2lab, lab2rgb, multithresh, bwareaopen, graythresh)

## Usage 
### 1. Download ComicSans_Filter.m into your MATLAB working directory.
### 2. Place your own sample image (.jpg, .png, etc.) in the same folder.
### 3. Update the default 'Me2.jpeg' filename on line 8 of ComicSans_Filter.m to match your image:
### 4. Run ComicSans_Filter.m in MATLAB to view the intermediate stages and final pop-art output.

## Optional Global Style Tweaks
- target_density (default 0.10): Controls overall ink coverage. Lower to 0.06–0.08 for thinner outlines, or raise to 0.13–0.15 for heavier comic ink.
- dot_freq (default 0.8): Adjusts the spacing of the halftone dots in the midtone regions.
- color_shadow, color_mid, color_light: Customise the RGB triplets in Operation 2 to change the pop-art colour palette.
