# A sloth on a bicycle: an 82-second demoscene demo in 20KB

**A sloth on a bicycle**, rewritten in pure C99 from the upstream demo [goodside/pelican-20k](https://github.com/goodside/pelican-20k). It starts as a crude doodle and ends in a black hole 82.5 seconds later, then loops. The whole demo, music included, is one Linux executable of at most 20,480 bytes, written in C99 and GLSL with a small assembly unpacker.

There are no images, 3D models, or audio files inside. The sloth, the scenery, and the soundtrack are all computed as it runs.

## About the video

**The video is rendered offline, not captured from the program running live.** Parts of the demo are far too slow for that on typical hardware.

- **Picture:** drawn frame by frame from this repo's shaders, either with the WebGL renderer or with Mesa software OpenGL.
- **Sound:** written by the C99 WAV exporter, or recorded from the executable.

A full render of all 2,475 frames is slow on a CPU. The WebGL page is the practical way to draw every frame.

## Rendering it offline (recommended)

**This is the best way to see it.** Running the demo live will probably skip frames on almost any graphics card. Rendering offline draws every frame at full quality and gives you a smooth video.

It draws in Chrome using WebGL, so it doesn't need Linux. You need Chrome, Python 3, a C99 compiler, and ffmpeg.

1. Write the soundtrack to a file and start a local web server:

   ```
   git clone https://github.com/bigslothulu/sloth-20k
   cd sloth-20k/src
   gcc -std=c99 -O2 wav.c -o wav -lm
   ./wav audio.wav
   python3 gen.py
   python3 mkweb.py
   python3 -m http.server -d web 8000
   ```

2. Open <http://localhost:8000/render.html> in Chrome and click **Render**. Keep the tab open and visible until it saves `sloth.h264`. To try it quickly first, set the frames to 0 and 60.

3. Stop the server with Ctrl+C, then join the picture and sound. Adjust the path if your downloads go somewhere else:

   ```
   ffmpeg -framerate 30 -i ~/Downloads/sloth.h264 -i audio.wav \
     -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -b:a 320k -shortest sloth.mp4
   ```

## Running it live

This runs the real 20KB program, but [rendering it offline](#rendering-it-offline-recommended) looks far better on most hardware.

Build `src/tiny` as below, or use a release binary if one is published, then:

```
chmod +x sloth_20k
./sloth_20k
```

It opens a 1920×1080 window. Any key quits.

- **System:** 64-bit Linux on Intel or AMD, with X11 (or XWayland).
- **Graphics:** OpenGL 4.3 or newer, with a compatibility profile.
- **Libraries:** glibc, libX11, and libGL.
- **Sound:** `pacat` or `aplay`. Without either, it plays silently.

**Expect it to be slow.** It keeps time with the music by skipping frames.

There is no error handling, because that costs bytes. With no display attached, it simply segfaults. Some antivirus tools may also flag it, since it unpacks itself in memory. You can build it yourself instead.

Packed size on this tree with GCC 13.3: **20,423 bytes**. SHA-256: `c514565776c1c1123d84e19b35b2ddf40dd2e2f322f0a9bcf70247c2e9257898`

## How it fits in 20KB

Nothing is stored that can be calculated, and what's left is compressed with a custom context-mixing packer.

| Part | Role |
| --- | --- |
| Sloth, bike, and shared shader code | signed-distance geometry and materials |
| Doodle, pixel-art, synthwave, and fractal scenes | opening acts |
| Space and the black hole | Saturn flyby, flock, Schwarzschild fall |
| Beach | daylight close-up |
| Timeline, cameras, and flight paths | director uniforms |
| Art styles | escalating looks |
| Edge smoothing, glow, and final color | post |
| Synthesizer and score | music |
| Window, OpenGL setup, and everything else | C99 player |
| Unpacker | x86-64 assembly |

- **Shapes are formulas.** The sloth is a signed distance field: a function that says how far any point is from its surface. The GPU steps along a ray for every pixel until it hits something.
- **Music is code.** A small software synthesizer plays a text score at startup.
- **The compressor is custom.** It predicts each bit from 16 different views of the preceding bytes and blends the guesses, a technique called context mixing.
- **The unpacker is x86-64 assembly**, including the file header, whose unused fields hold its constants. It unpacks into memory with `memfd_create` and starts the result with `execveat`.
- **Library functions are found by hash.** The program walks the loaded libraries and matches 3-byte hashes instead of storing function names.

## The black hole

Light near the hole follows null geodesics in Schwarzschild spacetime, the paths general relativity gives for a black hole that doesn't spin. Each ray is integrated in up to 90 steps.

**Physically based**

- **Bent light:** the rings of warped nebula, the far side of the disk arching over the top, and the occasional Einstein ring all come from the ray paths.
- **Spaghettification:** each point of a falling sloth falls freely on its own, so the rider stretches along the fall and narrows across it.
- **Freezing and fading:** as seen from far away, the sloths slow near the horizon and never cross it. Their light reddens and dims to black.

**Approximated or artistic**

- Farther than 20 Schwarzschild radii out, bending uses a weak-field formula.
- The redshift dims and tints colors plausibly, but doesn't shift a real spectrum.
- The exhaust trails are bent with a first-order formula.
- The disk's colors and brightness are styled. They ignore its temperature and rotation.
- The sloths have no strength at all, so they stretch smoothly. A real body would resist, then tear apart.

The black hole then becomes the doodle's pupil, and the demo loops.

## Building it

On Ubuntu 24.04:

```
sudo apt install gcc nasm python3 libgl-dev libx11-dev
cd src
gcc -std=c99 -O3 -march=native -ffast-math -fno-math-errno cm.c -o cm -pthread -lm
./all.sh 0 1
```

This writes `src/tiny`. Copy it to `sloth_20k` if you want that name. Exact size depends on the compiler version (GCC 13.3 here). The packed executable must stay at or under 20,480 bytes.

Shaders are in `sh/`, and the player, music, compressor, and unpacker are in `src/`. See [docs/NOTES.md](docs/NOTES.md) for what each file does, how the size searches work, and how to render the video.

## License

[MIT](LICENSE)
