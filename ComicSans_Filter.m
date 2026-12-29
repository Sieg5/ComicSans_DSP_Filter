% Theme: Pop-Art Style (Auto-Adaptive Version)
% 1. Pre-processing & Colour-Aware High-Pass Filter with Auto Thresholding
% 2. Automatic Multi-Level Quantization (Multi-Otsu)
% 3. Spatial Amplitude Modulation (Midtone Halftone Pattern)

clc; clear; close all;

input_file = 'peppers.png';   % sample photo included with MATLAB; change to your own

img = im2double(imread(input_file));
if size(img, 3) == 1          % greyscale photo: copy it into R, G and B
    img = repmat(img, 1, 1, 3);
end

% Displaying the original photo
figure; imshow(img); title('Original Image');

% PRE-PROCESSING: Edge-preserving smoothing & local contrast normalisation
% Smooths fine texture/noise while keeping object outlines sharp
smooth_img = imbilatfilt(img);
gray_img = rgb2gray(smooth_img);

% Boost local contrast on luminance only (preserves natural colour edges)
lab_img = rgb2lab(smooth_img);
L = lab_img(:,:,1) / 100;
lab_img(:,:,1) = adapthisteq(L) * 100;
prep_img = min(max(lab2rgb(lab_img, 'OutputType', 'double'), 0), 1);

% DSP OPERATION 1: Colour-Aware High-Pass Filter & Auto Edge Tuning
% Computes Sobel gradients per RGB channel so colour boundaries are caught
hx = [-1 0 1; -2 0 2; -1 0 1];
hy = hx';

edges_rgb = zeros(size(prep_img));
for c = 1:3
    grad_x = conv2(prep_img(:,:,c), hx, 'same');
    grad_y = conv2(prep_img(:,:,c), hy, 'same');
    edges_rgb(:,:,c) = sqrt(grad_x.^2 + grad_y.^2);
end
edges = max(edges_rgb, [], 3);

% Remove 1-pixel convolution border artefact
edges([1 end], :) = 0;
edges(:, [1 end]) = 0;

% Normalise using 99th percentile so isolated bright pixels don't skew scaling
sorted_edges = sort(edges(:));
p99 = sorted_edges(max(1, round(0.99 * numel(sorted_edges))));
edges_norm = mat2gray(min(edges, p99));

% Auto-tune threshold against the gradient map:
% Balances target ink density (~10%) against contour continuity (low speckle)
target_density = 0.10;
min_blob_size = max(15, round(0.0001 * numel(gray_img)));

otsu_t = graythresh(edges_norm);
t_low = max(0.08, 0.5 * otsu_t);
t_high = max(t_low + 0.2, min(0.85, 2.5 * otsu_t));
t_candidates = linspace(t_low, t_high, 30);

best_cost = inf;
best_thresh = otsu_t;
edge_mask = false(size(gray_img));

for t = t_candidates
    raw_mask = edges_norm > t;
    raw_count = sum(raw_mask(:));
    if raw_count == 0
        continue;
    end

    clean_mask = bwareaopen(raw_mask, min_blob_size);
    clean_count = sum(clean_mask(:));
    if clean_count == 0
        continue;
    end

    density = clean_count / numel(gray_img);
    structure_ratio = clean_count / raw_count; % Closer to 1 = cleaner outlines

    cost = abs(density - target_density) + 0.15 * (1 - structure_ratio);
    if cost < best_cost
        best_cost = cost;
        best_thresh = t;
        edge_mask = clean_mask;
    end
end

fprintf('Auto Edge Threshold: %.3f (Edge density: %.1f%%)\n', ...
    best_thresh, 100 * mean(edge_mask(:)));

figure; imshow(edge_mask);
title(sprintf('Op 1: Auto Edge Detection (t = %.2f)', best_thresh));

% DSP OPERATION 2: Automatic Multi-level Quantization
% Groups pixels into 3 adaptive tone bands and applies pop-art colours
pop_art = zeros(size(img));
color_shadow = [0.1, 0, 0.4]; % Dark Purple
color_mid    = [1, 0.2, 0.6]; % Hot Pink
color_light  = [1, 1, 0];     % Bright Yellow

thresh = multithresh(gray_img, 2);
thresh_low  = thresh(1);
thresh_high = thresh(2);

fprintf('Auto Quantization Thresholds: Low = %.3f, High = %.3f\n', ...
    thresh_low, thresh_high);

for c = 1:3
    channel = pop_art(:,:,c);
    channel(gray_img <= thresh_low) = color_shadow(c);
    channel(gray_img > thresh_low & gray_img <= thresh_high) = color_mid(c);
    channel(gray_img > thresh_high) = color_light(c);

    channel(edge_mask) = 0;

    pop_art(:,:,c) = channel;
end
figure; imshow(pop_art); title('Op 2: Quantization & Edges');

% DSP OPERATION 3: Halftone Pattern
% Applies comic-book dots in the automatically detected midtone regions
[rows, cols, ~] = size(img);
[X, Y] = meshgrid(1:cols, 1:rows);
dot_freq = 0.8;
halftone_pattern = (sin(X * dot_freq) + cos(Y * dot_freq)) > 0;

mid_mask = (gray_img > thresh_low & gray_img <= thresh_high);

for c = 1:3
    channel = pop_art(:,:,c);
    channel(mid_mask) = channel(mid_mask) .* (0.6 + 0.4 * double(halftone_pattern(mid_mask)));
    pop_art(:,:,c) = channel;
end

figure; imshow(pop_art); title('Op 3: Pop-Art Result');

% Save the input and the result for the README
imwrite(img, 'original.png');
imwrite(pop_art, 'result.png');
