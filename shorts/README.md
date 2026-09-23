# Comeback — 8s 9:16 Motivational Short

Final deliverable: **`comeback_9x16.mp4`** — 1080×1920, 24 fps, exactly 8.000 s (192 frames),
H.264 + AAC stereo, −14.0 LUFS integrated (shorts spec).

> Voiceover (deep voice, lands at 3.55 s over the shadow-dissolve beat):
> *"Don't announce your comeback. Become impossible to ignore."*

## Edit map (frame-accurate hard cuts)

| # | t (s)   | Shot                                    | Motion            |
|---|---------|-----------------------------------------|-------------------|
| 1 | 0.00–1.17 | Gym: man walks into shadows            | slow push-in      |
| 2 | 1.17–2.08 | Rain street, neon reflections           | slow pull-out     |
| 3 | 2.08–3.04 | Alone: heavy deadlift                   | push-in           |
| 4 | 3.04–4.00 | Laptop, late night, screen glow         | push toward face  |
| 5 | 4.00–5.00 | Disappears into alley darkness          | push-in           |
| 6 | 5.00–5.92 | Standing in pouring rain                | pull-out          |
| 7 | 5.92–6.79 | Hands typing, extreme close             | push on keys      |
| 8 | 6.79–8.00 | Sunrise silhouette walks to camera      | push-in + caption |

End caption fades in at 6.25 s: **BECOME IMPOSSIBLE TO IGNORE** (rendered by `caption.py`,
composited with alpha fade; the bundled ffmpeg build has no `drawtext`).

## Sound design (fully synthesised, mixed under the VO)

- Pink-noise rain bed (340–5600 Hz) + slow-tremolo sub drone (48/72.5/96 Hz)
- Heartbeat-style 58 Hz impacts on a tightening pulse (0.7 s → 6.6 s)
- Noise riser 5.2–7.4 s into a 41 Hz sub hit on the sunrise reveal
- VO sits ~16 dB above the bed; final static gain trims the mix to −14 LUFS
  (dynamic loudnorm was ducking the VO, so normalisation is two-pass static)

## Rebuild

```bash
bash build.sh        # needs ffmpeg (FFMPEG=/path/to/ffmpeg to override)
python3 caption.py   # regenerate the caption plate after text changes
```

`build.sh` is the single source of truth for timing, grading
(teal/amber `colorbalance`, contrast, grain, vignette) and the audio graph.
Source stills and the VO live in `assets/`.
