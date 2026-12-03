# Licenses / provenance

- **Music**: all compositions (melodies, chord charts, arrangements, the leitmotif and the ding/stream-ended motifs) were written for Outrage Odyssey on 2026-12-02. I did not quote or deliberately imitate any existing melody. Chord progressions are common harmonic vocabulary.
- **Instrument sounds**: **every instrument is synthesized from math** in `src/snesdsp/instruments.py`. That covers the additive single-cycle waves, FM e-piano and bell, formant-synthesized "ah"/"hey" voice, sine-sweep kicks, filtered-noise snare, clap, hats, crash and shutter, the two-square 808-style cowbell, and the additive orchestra hit. No recorded samples, sample packs, loops or third-party audio are used, and there are no CC0 samples either, so there is nothing to attribute.
- **Hardware model**: the Gaussian interpolation table is computed from the reconstruction formula published by the higan/ares emulator authors (it describes the factual hardware table). The BRR, ADSR, noise LFSR and echo behaviour follow the public SNESdev wiki and Anomie's S-DSP document (cited in RESEARCH.md). All code in `src/` is original.
- **Tools**: Python 3, numpy, scipy, pyloudnorm, soundfile, matplotlib, and ffmpeg (libvorbis, libmp3lame) for encoding.
- Ownership: work made for Jeremias Rodriguez / Obsidian Crow Studios' Outrage Odyssey.
