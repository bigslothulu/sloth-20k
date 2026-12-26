# a sloth on a bicycle: an 82-second demoscene demo in 20kb

[![twelve moments from the demo, from a crude doodle to a black hole](docs/preview.jpg)](docs/preview.jpg)

**[Watch the video on X](https://x.com/lilslothulu/status/2136840025379672282)**, where it was first posted, or [download it in 540p quality](../../releases/latest) (72.4 MB).

**a sloth on a bicycle**, rewritten in c99 from the upstream demo [goodside/pelican-20k](https://github.com/goodside/pelican-20k). it starts as a crude doodle and ends in a black hole 82.5 seconds later, then loops. the whole demo, music included, is one 20,423 byte linux executable, written in c99 and glsl with a small assembly unpacker.

there are no images, 3d models, or audio files inside. the sloth, the scenery, and the soundtrack are all computed as it runs.

## about the video

**the video is rendered offline, not captured from the program running live.** parts of the demo are far too slow for that on typical hardware.

- **picture:** drawn frame by frame from this repo's shaders, either with the webgl renderer or with mesa software opengl.
- **sound:** written by the c99 wav exporter, or recorded from the executable.

a full render of all 2,475 frames is slow on a cpu. the webgl page is the practical way to draw every frame.

## rendering it offline (recommended)

**this is the best way to see it.** running the demo live will probably skip frames on almost any graphics card. rendering offline draws every frame at full quality and gives you a smooth video.

it draws in chrome using webgl, so it doesn't need linux. you need chrome, python 3, a c99 compiler, and ffmpeg.

1. write the soundtrack to a file and start a local web server:

   ```
   git clone https://github.com/bigslothulu/sloth-20k
   cd sloth-20k/src
   gcc -std=c99 -O2 wav.c -o wav -lm
   ./wav audio.wav
   python3 gen.py
   python3 mkweb.py
   python3 -m http.server -d web 8000
   ```

2. open <http://localhost:8000/render.html> in chrome and click **render**. keep the tab open and visible until it saves `sloth.h264`. to try it quickly first, set the frames to 0 and 60.

3. stop the server with ctrl+c, then join the picture and sound. adjust the path if your downloads go somewhere else:

   ```
   ffmpeg -framerate 30 -i ~/Downloads/sloth.h264 -i audio.wav \
     -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -b:a 320k -shortest sloth.mp4
   ```

## running it live

this runs the real 20kb program, but [rendering it offline](#rendering-it-offline-recommended) looks far better on most hardware.

build `src/tiny` as below, or use a release binary if one is published, then:

```
chmod +x sloth_20k
./sloth_20k
```

it opens a 1920×1080 window. any key quits.

- **system:** 64-bit linux on intel or amd, with x11 (or xwayland).
- **graphics:** opengl 4.3 or newer, with a compatibility profile.
- **libraries:** glibc, libx11, and libgl.
- **sound:** `pacat` or `aplay`. without either, it plays silently.

**expect it to be slow.** it keeps time with the music by skipping frames.

there is no error handling, because that costs bytes. with no display attached, it simply segfaults. some antivirus tools may also flag it, since it unpacks itself in memory. you can build it yourself instead.

packed size on this tree with gcc 13.3: **20,423 bytes**. sha-256: `c514565776c1c1123d84e19b35b2ddf40dd2e2f322f0a9bcf70247c2e9257898`

## how it fits in 20kb

nothing is stored that can be calculated, and what's left is compressed with a custom context-mixing packer.

| part | role |
| --- | --- |
| sloth, bike, and shared shader code | signed-distance geometry and materials |
| doodle, pixel-art, synthwave, and fractal scenes | opening acts |
| space and the black hole | saturn flyby, flock, schwarzschild fall |
| beach | daylight close-up |
| timeline, cameras, and flight paths | director uniforms |
| art styles | escalating looks |
| edge smoothing, glow, and final color | post |
| synthesizer and score | music |
| window, opengl setup, and everything else | c99 player |
| unpacker | x86-64 assembly |

- **shapes are formulas.** the sloth is a signed distance field: a function that says how far any point is from its surface. the gpu steps along a ray for every pixel until it hits something.
- **music is code.** a small software synthesizer plays a text score at startup.
- **the compressor is custom.** it predicts each bit from 16 different views of the preceding bytes and blends the guesses, a technique called context mixing.
- **the unpacker is x86-64 assembly**, including the file header, whose unused fields hold its constants. it unpacks into memory with `memfd_create` and starts the result with `execveat`.
- **library functions are found by hash.** the program walks the loaded libraries and matches 3-byte hashes instead of storing function names.

## the black hole

light near the hole follows null geodesics in schwarzschild spacetime, the paths general relativity gives for a black hole that doesn't spin. each ray is integrated in up to 90 steps.

**physically based**

- **bent light:** the rings of warped nebula, the far side of the disk arching over the top, and the occasional einstein ring all come from the ray paths.
- **spaghettification:** each point of a falling sloth falls freely on its own, so the rider stretches along the fall and narrows across it.
- **freezing and fading:** as seen from far away, the sloths slow near the horizon and never cross it. their light reddens and dims to black.

**approximated or artistic**

- farther than 20 schwarzschild radii out, bending uses a weak-field formula.
- the redshift dims and tints colors plausibly, but doesn't shift a real spectrum.
- the exhaust trails are bent with a first-order formula.
- the disk's colors and brightness are styled. they ignore its temperature and rotation.
- the sloths have no strength at all, so they stretch smoothly. a real body would resist, then tear apart.

the black hole then becomes the doodle's pupil, and the demo loops.

## building it

on ubuntu 24.04:

```
sudo apt install gcc nasm python3 libgl-dev libx11-dev
cd src
gcc -std=c99 -O3 -march=native -ffast-math -fno-math-errno cm.c -o cm -pthread -lm
./all.sh 0 1
```

this writes `src/tiny`. copy it to `sloth_20k` if you want that name. exact size depends on the compiler version (gcc 13.3 here). the packed executable must stay at or under 20,480 bytes.

shaders are in `sh/`, and the player, music, compressor, and unpacker are in `src/`. see [docs/notes.md](docs/NOTES.md) for what each file does, how the size searches work, and how to render the video.

## license

[mit](LICENSE)
