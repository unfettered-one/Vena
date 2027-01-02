# Third-party notices

`src/editor/code.blood`, `src/view/editor.blood`, `src/view/window_tests.blood`, and `src/system/pick.blood` are adapted from [Transfuse](https://github.com/s-kris/transfuse).

MIT License

Copyright (c) 2026 Sai Krishna

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## OpenMono

The Vena app bundle includes four OpenMono font files. They are used as
shipped by the upstream project, with no changes.

| Bundled file | Bundle path | SHA-256 |
| --- | --- | --- |
| `assets/fonts/OpenMono-Regular.ttf` | `Contents/Resources/Fonts/OpenMono-Regular.ttf` | `bbda8a0991d8b6383c5c47dd4b77dbe7520bc8ccb4cf053958222bca2421be5b` |
| `assets/fonts/OpenMono-Medium.ttf` | `Contents/Resources/Fonts/OpenMono-Medium.ttf` | `43f30eaee7a72d2c09597b88f972914948f5fbbff12707eebc2e88856f5ae7b7` |
| `assets/fonts/OpenMono-SemiBold.ttf` | `Contents/Resources/Fonts/OpenMono-SemiBold.ttf` | `fed7594185931abb3428365ff8e4c95636adc9bfd5140ee6a50334d6081e4fc9` |
| `assets/fonts/OpenMono-Bold.ttf` | `Contents/Resources/Fonts/OpenMono-Bold.ttf` | `a7ac8e6efbd3b408a406336d73afa5a260c741aa21fa08662f2b0831a59e591c` |
| `assets/fonts/OFL.txt` | `Contents/Resources/Fonts/OFL.txt` | `1cd7104eb5b154ededc31554380a42d73aff422da1be1e726e3317581b6b4962` |

- Project: OpenMono, from <https://github.com/anomalyco/openmono>.
- Release: `v1.002`, asset `OpenMono-1.002.zip`, files `ttf/OpenMono-{Regular,Medium,SemiBold,Bold}.ttf` and `OFL.txt`.
- License: SIL Open Font License, Version 1.1. The full text is in `assets/fonts/OFL.txt`, and the bundle carries a copy at `Contents/Resources/Fonts/OFL.txt`.
- Copyright:
  - Copyright (c) 2015-2026, Renzhi Li (aka. Belleve Invis, belleve@typeof.net)
  - Copyright (c) 2025, Ahmed Hatem (https://github.com/ahatem)
  - Copyright (c) 2026, Anomaly
- OpenMono is built on Iosevka by Belleve Invis.

The OpenMono font software is not modified. The OFL reserved font name
restriction applies to modified versions only.

`tools/bundle-mac.sh` copies these files into the app bundle.
