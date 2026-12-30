# Dodo
The perfect Lock Screen redesign

Fork of [ginsudev/Dodo](https://github.com/ginsudev/Dodo) by Ginsu (Noah Little),
licensed under GPL-3.0 (see LICENSE).

## Changes in 5.0.8
- Fix bottom content sitting too low and being clipped by the screen edge on
  first lock screen display (it only corrected itself after scrolling):
  the hosting view's constraints are now installed in `viewDidLoad` instead
  of `viewDidAppear`, activated once instead of being re-added on every
  appearance, and layout is forced in `viewWillAppear`/`viewDidAppear`.
- No visual or effect changes.

Requires com.ginsu.comet and com.ginsu.gscore.
