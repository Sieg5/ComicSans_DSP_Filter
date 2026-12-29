# Comic-Style Image Filter (MATLAB)

Turns a photo into a pop-art comic picture with black outlines, three flat colours and a dot pattern. The thresholds are worked out from each photo, so they don't need to be set by hand.

| Original | Result |
|---|---|
| ![Original photo](original.png) | ![Comic-style result](result.png) |

## How it works

1. **Smooth the photo.** A bilateral filter removes fine texture but keeps the main edges sharp. Local contrast is then increased so that edges show up in dark areas too.
2. **Find the outlines.** Sobel filters are applied to the red, green and blue channels by 2D convolution, and the strongest edge at each pixel is kept. The script tries 30 thresholds and picks the one that gives about 10% outline pixels with the least speckle.
3. **Reduce the colours.** Otsu's method splits the image into dark, middle and bright areas. These become purple, pink and yellow, with the outlines drawn in black.
4. **Add the dots.** A repeating pattern made from a sine and a cosine wave darkens parts of the middle areas, like the dots in a printed comic.

## Run it

You need MATLAB with the Image Processing Toolbox.

1. Download `ComicSans_Filter.m` and run it. It uses `peppers.png`, a sample photo that comes with MATLAB.
2. To use your own photo, put it in the same folder and change `input_file` at the top of the script.

The script shows each stage and saves `original.png` and `result.png`.

## Settings you can change

| Setting | Default | Effect |
|---|---|---|
| `target_density` | 0.10 | Amount of outline. Lower gives thinner lines |
| `dot_freq` | 0.8 | Dot spacing. Lower gives larger, wider-spaced dots |
| `color_shadow`, `color_mid`, `color_light` | Purple, pink, yellow | The three colours |
