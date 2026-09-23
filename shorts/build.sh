#!/usr/bin/env bash
# Assembles the 8s 9:16 motivational short from stills + VO + synthesised sound bed.
#
#   8 shots | frame-accurate hard cuts | Ken Burns motion | film grain + vignette
#   teal/amber grade | synthesised rain, drone, heartbeat impacts, riser, hit
#   VO lands at 3.55s and carries over the shadow-dissolve into the sunrise.
#
# Usage: bash build.sh          (FFMPEG=/path/to/ffmpeg to override)
set -euo pipefail

ROOT="/home/user/Gabby_os/shorts"
A="$ROOT/assets"
FF="${FFMPEG:-/home/user/.local/lib/python3.11/site-packages/imageio_ffmpeg/binaries/ffmpeg-linux-x86_64-v7.0.2}"
OUT="$ROOT/comeback_9x16.mp4"

W=1080; H=1920; FPS=24
VO_START=3.55                 # vo.mp3 measures 3.58s -> 3.55 + 3.58 = 7.13s, inside 8.00

SHOT=(shot01_shadows shot02_rain_street shot03_gym_training shot04_laptop_night \
      shot05_shadow_walk shot06_rain_solo shot07_screen_close shot08_sunrise)
FRAMES=(28 22 23 23 24 22 21 29)   # sums to 192 frames = exactly 8.000s @ 24fps
# per-shot zoompan motion: slow push-in, slow pull-out, or pan toward a focal point
ZEX=("zoompan=z='min(1.035+0.00110*on,1.18)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'" \
     "zoompan=z='min(1.16-0.00130*on,1.20)':x='iw/2-(iw/zoom/2)':y='ih*0.62-(ih/zoom/2)'" \
     "zoompan=z='min(1.030+0.00130*on,1.20)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'" \
     "zoompan=z='min(1.040+0.00120*on,1.19)':x='iw/2-(iw/zoom/2)':y='ih*0.35-(ih/zoom/2)'" \
     "zoompan=z='min(1.045+0.00105*on,1.17)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'" \
     "zoompan=z='min(1.15-0.00140*on,1.19)':x='iw/2-(iw/zoom/2)':y='ih*0.55-(ih/zoom/2)'" \
     "zoompan=z='min(1.050+0.00160*on,1.22)':x='iw/2-(iw/zoom/2)':y='ih*0.72-(ih/zoom/2)'" \
     "zoompan=z='min(1.020+0.00095*on,1.14)':x='iw/2-(iw/zoom/2)':y='ih*0.52-(ih/zoom/2)'")

TOTAL_FRAMES=0; for f in "${FRAMES[@]}"; do TOTAL_FRAMES=$((TOTAL_FRAMES + f)); done
DUR=$(python3 -c "print($TOTAL_FRAMES/$FPS)")
echo "shots=${#SHOT[@]} frames=$TOTAL_FRAMES duration=${DUR}s"

# ---- inputs -----------------------------------------------------------------
IN=()
# zoompan consumes a SINGLE input frame per still and emits d output frames,
# so the images must NOT loop (a looping input floods the concat with shot 1)
for i in "${!SHOT[@]}"; do
  IN+=(-i "$A/${SHOT[$i]}.png")
done
IN+=(-loop 1 -t "$DUR" -i "$A/caption.png" -i "$A/vo.mp3")
CAP=$((${#SHOT[@]})); VOI=$((CAP + 1))

# ---- filtergraph ------------------------------------------------------------
GRADE="eq=contrast=1.13:brightness=-0.035:saturation=0.80,colorbalance=rs=0.022:gs=0.004:bs=-0.030:rm=0.014:gm=-0.006:bm=0.026:rh=0.010:gh=0.002:bh=-0.014,unsharp=5:5:0.55:5:5:0.0,noise=alls=11:allf=t+u,vignette=PI/5,setsar=1,format=yuv420p"

GRAPH=""
for i in "${!SHOT[@]}"; do
  GRAPH+="[$i:v]scale=1620:2902,crop=$W:$H,${ZEX[$i]}:d=${FRAMES[$i]}:s=${W}x${H}:fps=$FPS,"
  GRAPH+="$GRADE,setpts=PTS-STARTPTS[v$i];"
done

# hard cuts: concat keeps every frame, so the total stays frame-exact
CONCAT=""
for i in "${!SHOT[@]}"; do CONCAT+="[v$i]"; done
GRAPH+="${CONCAT}concat=n=${#SHOT[@]}:v=1:a=0[x7];"
GRAPH+="[$CAP:v]fade=t=in:st=6.25:d=0.55:alpha=1[cap];"
GRAPH+="[x7][cap]overlay=0:0:format=auto:enable='gte(t,6.25)'[x8];"
GRAPH+="[x8]fade=t=in:st=0:d=0.22,fade=t=out:st=7.66:d=0.34,fps=$FPS,format=yuv420p[vout]"

# ---- sound design (synthesised: rain, drone, impacts, riser, hit) -----------
RAIN="anoisesrc=duration=$DUR:color=pink:amplitude=0.55,highpass=f=340,lowpass=f=5600,tremolo=f=1.3:d=0.16,volume=0.06[rain]"
DRONE="sine=frequency=48:duration=$DUR[s1];sine=frequency=72.5:duration=$DUR[s2];sine=frequency=96:duration=$DUR[s3];"
DRONE+="[s1]volume=0.55[a1];[s2]volume=0.30[a2];[s3]volume=0.16[a3];"
DRONE+="[a1][a2][a3]amix=inputs=3:normalize=0,lowpass=f=220,tremolo=f=0.22:d=0.45,volume=0.5[drone]"
# heartbeat-ish impacts on a tightening pulse (a filter pad is consumed once, so asplit)
IMP="sine=frequency=58:duration=0.26[i0];[i0]volume='exp(-11*t)':eval=frame[i0e];"
IMP+="[i0e]asplit=8[p1][p2][p3][p4][p5][p6][p7][p8];"
IMP+="[p1]adelay=700|700[i1];[p2]adelay=1550|1550[i2];[p3]adelay=2400|2400[i3];"
IMP+="[p4]adelay=3250|3250[i4];[p5]adelay=4100|4100[i5];[p6]adelay=4950|4950[i6];"
IMP+="[p7]adelay=5800|5800[i7];[p8]adelay=6600|6600[i8];"
IMP+="[i1][i2][i3][i4][i5][i6][i7][i8]amix=inputs=8:normalize=0,volume=1.0[impacts]"
RISER="anoisesrc=duration=2.2:color=white:amplitude=0.30,bandpass=f=1800:width_type=h:w=1500,"
RISER+="afade=t=in:st=0:d=2.2,volume=0.20,adelay=5200|5200[riser]"
HIT="sine=frequency=41:duration=1.5[h0];[h0]volume='exp(-4.5*t)':eval=frame,adelay=6960|6960[hit]"

GRAPH+=";$RAIN;$DRONE;$IMP;$RISER;$HIT;"
GRAPH+="[$VOI:a]volume=2.2,adelay=3550|3550[vo];"
GRAPH+="[rain][drone][impacts][riser][hit][vo]amix=inputs=6:normalize=0:duration=longest,"
# static gain: pre-norm mix measures -13.5 LUFS -> -0.5 dB lands it on -14 LUFS
# (dynamic loudnorm was boosting the silent bed and ducking the VO)
GRAPH+="alimiter=limit=0.9:level=disabled,afade=t=in:st=0:d=0.10,afade=t=out:st=7.50:d=0.50,volume=-0.5dB,"
GRAPH+=""
GRAPH+="aformat=channel_layouts=stereo,aresample=44100,atrim=0:$DUR[aout]"

echo "$GRAPH" > "$ROOT/_filtergraph.txt"

"$FF" -y -hide_banner -loglevel error -stats "${IN[@]}" \
  -filter_complex "$GRAPH" \
  -map "[vout]" -map "[aout]" \
  -c:v libx264 -preset slow -crf 19 -profile:v high -pix_fmt yuv420p \
  -r $FPS -g 48 -movflags +faststart \
  -c:a aac -b:a 192k -ar 44100 \
  -t "$DUR" \
  "$OUT"

echo "BUILT -> $OUT"
