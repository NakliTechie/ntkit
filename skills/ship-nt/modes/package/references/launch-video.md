## The launch video (Phase 2)

Made by brag, vendored in [`brag/`](brag/VENDORED.md). You assemble the direction and take the output; brag owns the story, visuals, audio and render.

> **Default: quick, clean and peppy.** A launch video or promo is designed plates plus static screenshots of the live
> app: title, the claim, two or three screenshots with callouts, the URL. Do not record real playback, drive the app,
> load models or rebuild real screens for a promo. Take still screenshots of the live page and animate around them.
> Reason: recorded promos were taking as long as the work they announce; a promo should take
> minutes, not hours.
>
> **Only when the user explicitly asks for real playback** ("record it running", "real footage", "proof video"):
> build a proof video from recorded footage instead. That is a hands-on production that runs outside `/ship-nt package`
> and outside this kit; its numbers come from the recorded run. The footage
> is throwaway, deleted after you post, but you cannot re-record it mid-work: the recorder marks the folder with a
> `.source` file so windup's marketing sweep does not delete it before you post.

### Pick the mode: who watches it

| Mode | For | Length |
|---|---|---|
| `demo` (default) | People who will use or install it | 15–25 s |
| `promo` | Leadership and non-technical viewers | 35–45 s |

Use `promo` when the user asks for a promo, or names a leadership, executive or non-technical audience. Otherwise use `demo`.

### Pick the path: which brag runs

| When | Path | Read and follow |
|---|---|---|
| You are a current Claude Opus model (brag's own docs name Opus 5.5), and the user did not ask for the full workflow or a voiceover | brag-slim: you build and render the video with local tools | `brag/slim.md` |
| Any other model, you cannot tell which model you are, or the user asked for the full workflow or a voiceover | full brag: Hyperframes builds and renders | `brag/brag.md` |

Read the file and follow it for the rest of this step, with the direction below as the user's input. The selected workflow is bundled with this skill. Read `<skill-dir>` in either file as `$SKILL/modes/package/references/brag/`.

### Preconditions: a miss skips the video, it never blocks the run

- **`ffmpeg -version` exits 0.** A Homebrew upgrade can leave a binary on `PATH` that no longer loads its libraries; the fix is `brew upgrade ffmpeg`.
- **A surface to show**: a browser app, or a CLI whose transcripts show it working.
- **Full path only**: `node --version` is 22 or later, `npx hyperframes doctor` passes, and the Hyperframes companion skills are installed (`npx hyperframes skills`). Offline or refused → skip with the reason.
- **Music** is not vendored (license; `brag/VENDORED.md`). The full path runs without it, or with a track the user supplies; tracks in `brag/assets/music/` stay out of commits.

### The direction

Hand brag one brief with every item below; do not invoke it and then feed the direction piece by piece.

- **Input**: the project directory; the deployed URL only when the repo cannot be served locally.
- **Tone** from the style named in the project’s design brief:

  | Shape | brag tone |
  |---|---|
  | Calm | `polished` |
  | Dense | `app-store` |
  | Mono | `deadpan` |

  No Unity sentence → `polished`. Use the loud presets (`chaotic`, `yc-parody`, `cinematic`) only when the user asks for one.
- **On-screen words, every tone**: tell brag that this rule overrides the example lines in its `tones.md`. Every line of on-screen text and narration is either a name (the product name, a feature name, a number with its unit) or a full sentence with a subject and a verb. A tone changes the size, speed and loudness of the words, never whether they form sentences. Avoid the shapes in the repo's `ATTEST.md` section 4.4; in video the common ones are verbless fragments for rhythm ("Obvious mistake.", "One file. No server."), a denial of a view nobody stated followed by a reveal, a tagline written to be quoted rather than to say what the product does, and a metaphor in place of what the product does. Test each line by deleting it: if the viewer loses no fact about the product, cut it. Check `share-copy.txt` and every plate against this rule before step 3.
- **Length**: for `promo`, pass `--duration 40` on either path. `demo` takes brag's default.
- **Voice (narration)**: narrate `promo` videos by default. Pass `--voice`, which routes to the full brag path, since brag-slim does no voiceover. Brag's default Kokoro voice `af_heart` is a soft, warm female voice; keep it. Direct brag to keep the voiceover soft and low — the voice track about `0.7`, the music well under it — so it reads as a calm bed, not an announcer. `demo` stays silent unless the user asks for voice. When the full path is unavailable, skip the voice, like the video itself.
- **Storyboard beats, `demo`**: when the `/guide-nt` generator (`guide/capture.*` or `demo/capture.*`) defines `HERO_FLOW`, pass those captures in order as the entry → key action → result beats, each with its target (URL or command). Without `HERO_FLOW`, derive the flow from the README's "how it works" and the main route.
- **Storyboard beats, `promo`**: one beat per key feature the product has today, from the README and the feature list. Each beat is one short full sentence saying what the viewer gets from it, held 3–4 s, over a screen that moves: crop, zoom, pan, or a desktop screen paired with a phone screen. Open with who it is for; add no supporting line unless it earns its place.
- **What, not how or who (`promo`)**: show what the product lets the viewer do. Leave out approvals and sign-off, verification methods, owners, deadlines, statuses, roles and security mechanics. Crop or mask that part of a screen; never edit the text inside one.
- **No technical artefacts (`promo`)**: no URL, repo, install line, command, code, version string or hash, file name, stack name, or jargon (API, passkey, token, database) in any line or on any screen. Crop address bars and version lines out of screens.
- **Data**: the demo seed (`demo/seed/`) when it exists. Never real user data, secrets or credentials, in the brief or on a screen.
- **Claims**: only what the README and the gate findings support. No invented numbers, users, or testimonials.
- **Audience**: who it is for, said on screen in the first 10 seconds, in the README's words. When the README never names an audience, derive one from what the product does and its stated scope and limits. When the user names the audience, use their words.
- **Sample-data label**: when screens show fictional sample content and a real person or organisation is named on screen, every frame with a screen carries a small, readable "Sample data" label.
- **Last beat, `demo`**: the name and how to get it: the deployed URL when there is one, else the repo URL and the install line.
- **Last beat, `promo`**: the name alone. The caption and the post carry the link.
- **Full path, no waiting**: brag's step 4 starts a preview and asks before it renders. Render straight away unless the user is present and asked to review; `/ship-nt package` checks the result itself (step 3 below, then the stranger test).

### Take the output

Both paths write `brag-output/` (or `brag-output-<timestamp>/` when that exists) in the project root.

1. Copy `brag.mp4` → `marketing/launch.mp4` and `brag.jpg` → `marketing/launch.jpg`.
2. Copy `share-copy.txt` → `plan/launch-caption.txt` and `brag-plan.md` → `plan/launch-video-plan.md`. Phase 3 starts its caption from the first.
3. Run `"$SKILL/modes/package/references/bake-poster.sh" marketing/launch.mp4 marketing/launch.jpg`.
4. Measure the file: `python3 "$SKILL/modes/package/references/check-video.py" marketing/launch.mp4 --duration 15-25` for `demo`, or `--duration 35-45 --audio yes` for a narrated `promo`; add `--hold START-END` for each hold the plan marks. It prints one line per check with the measured value: size, frame rate, length, frame count, audio stream, black stretches of 0.5 s or more, still stretches over 3 s, integrated loudness against -14 LUFS ± 1, and true peak at or below -1 dBTP. A FAIL line is fixed and the file re-rendered before Phase 3; quote the lines in the summary.
5. Delete the `brag-output*/` folder. On any failed render, delete it too and say so; windup's marketing sweep also catches a leftover.
6. Over 25 MB, re-encode the video at `-crf 23`, then run step 3 again.
