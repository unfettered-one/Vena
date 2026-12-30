# Vena

Vena is a native code editor in development for macOS, Windows, and Linux. It aims to make the everyday VS Code workflow faster, lighter, and easier to use, including on small remote servers.

## Run the macOS preview

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and the Xcode Command Line Tools on Apple silicon. From the repository root, run:

```sh
blood check
blood lint
mkdir -p build
blood build --strip-blame -o build/vena
tools/bundle-mac.sh build/vena
open build/Vena.app
```

Click the scratch buffer to type. The preview keeps text in memory and discards it when you quit. Windows and Linux remain release targets; this preview has only been verified on macOS.

## Summarize benchmark samples

In `bench`, run `blood run < samples.txt`. Supply one timing in nanoseconds per line, or `error` for a failed sample. The tool reports the median and nearest-rank p95 for successful samples and exits nonzero when a sample fails. It does not collect timings.
