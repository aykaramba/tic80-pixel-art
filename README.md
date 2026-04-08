# TIC80 Pixel Art - Rendering Style Demo

```
  _____ ___ ____ ___   ___    ____  _          _      _         _   
 |_   _|_ _/ ___( _ ) / _ \  |  _ \(_)_  _____| |    / \   _ __| |_ 
   | |  | | |   / _ \| | | | | |_) | \ \/ / _ \ |   / _ \ | '__| __|
   | |  | | |__| (_) | |_| | |  __/| |>  <  __/ |  / ___ \| |  | |_ 
   |_| |___\____\___/ \___/  |_|   |_/_/\_\___|_| /_/   \_\_|   \__|
 ```
<p align="center">
<img width="852" height="436" alt="screenshot" src="https://github.com/user-attachments/assets/087a7cc9-7a00-4efe-8e96-d18fe0bd0d05" />
</p>

This is a test to see how we can render low resolution TIC80 fantasy computer style
graphics at a larger resolution without applying anti-aliasing. The technique is 
for the (renderer-with-scaling ... ) function to render to a low resolution texture and then
render the texture at a higher resolution.

This might be one approach to give Sketch the ability to render out TIC80 style
pixel art without applying anti-aliasing. 

If something like this were implemented, perhaps we can tell Sketch how to
render in this style like this:

```
(defsketch my-pixel-demo ((title "My Pixel Demo")
                             (lowres-x 200)
                             (lowres-y 100)
                             (highres-x 1200)
                             (highres-y 600)))
```

Just a thought for future consideration.


INSTRUCTIONS:
--
1. Load the package: (ql:quickload :tic80-pixel-art)
2. Run the demo: (tic80-pixel-art:renderer-with-scaling)
3. Press ESC to close the demo.

