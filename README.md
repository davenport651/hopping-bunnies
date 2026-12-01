# Hopping Bunnies

An ad-free 8-bit bunny screensaver for Roku. Four bunnies hop around a meadow; every so often a carrot falls from the sky, and they all race to it.

Free forever. No ads, no tracking, no network calls at all — it's just bunnies.

## Why this exists

Our family's Roku ran the Aquatic Life aquarium — Jim Sachs's *Marine Aquarium* — as its screensaver for years, and my kids loved that fish tank. When Fox bought Roku, Sachs declined to renew the license ("I can't be part of the Fox world"), and Roku scheduled Aquatic Life for removal on December 1, 2026 — automatically switching everyone still using it to Roku City, the screensaver Roku sells advertising against.

My kids were genuinely sad about losing the marine aquarium. So instead of an ad screen, we made bunnies.

The story behind the aquarium's removal:

- [Ars Technica's reporting on Sachs's decision](https://tech.slashdot.org/story/26/11/06/2051253/) (via Slashdot)
- [Cord Cutters News, which broke the story](https://cordcuttersnews.com/roku-will-remove-its-popular-aquatic-life-screensaver-next-week/)

Made for the smiles, not the clicks.

## What it does

- 4 tinted bunnies (pink, yellow, blue, brown) hopping gently all over an 8-bit meadow, 1920×1080 — both axes, the whole field, drawn a little smaller when they're farther back
- Every ~15–35 seconds a carrot drops from the sky; every bunny hops to it, and the first one there eats it
- Sprite animation only — no video, no audio, no network

## Install (sideload)

1. Zip the *contents* of this repo, so the `manifest` sits at the zip root.
2. Put your Roku in developer mode, open its developer page in a browser, upload the zip, and install it.
3. On the Roku: **Settings → Theme → Screensavers → Hopping Bunnies → Set as screensaver.**

Notes: a Roku has exactly one developer slot, so sideloading this replaces any other sideloaded channel. Roku OS updates can wipe sideloaded channels — keep the zip somewhere handy; re-uploading takes a minute.

A free Channel Store release is in the works.

## Privacy

The screensaver makes no network calls and collects nothing. Privacy policy: https://davenport651.github.io/hopping-bunnies/privacy-policy.html

## Assets

All in `images/`:

- `bunny_hop_0..3.png` — one greyscale 4-frame hop cycle (crouch, launch, mid-air, land). Each bunny in the scene tints its copy (that's why the sprite is greyscale). AI-generated, keyed to transparency.
- `bunny_sheet_alpha.png` — the full keyed sprite sheet, if you want to re-slice the frames differently.
- `carrot.png` — the carrot.
- `background.png` — the meadow, 1920×1080.
- `icon_focus_hd.png` / `icon_side_hd.png` — placeholders for now.

## Known gaps

- Bunnies don't flip when hopping left yet.
- Channel icons are still placeholders.
