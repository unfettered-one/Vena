# Vena

Vena is a native code editor in development for macOS, Windows, and Linux. It aims to make the everyday VS Code workflow faster, lighter, and easier to use, including on small remote servers.

It opens folders and files, highlights code, searches, shows git changes, runs terminals, and shows problems and definitions from language servers. Extensions and remote projects are not there yet. Vena has only been run on macOS with Apple silicon so far.

## Run it

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and the Xcode Command Line Tools. From the repository root, run:

```sh
mkdir -p build
blood build --strip-blame -o build/vena
tools/bundle-mac.sh build/vena
open build/Vena.app
```

To open a folder directly, run `build/Vena.app/Contents/MacOS/Vena FOLDER`.

Press ⌘P to go to a file and ⇧⌘P to see every command with its keys.

Vena starts a language server when one is installed: `blood`, `rust-analyzer`, `clangd`, `pyright-langserver`, or `typescript-language-server`.

## Check that everything works

```sh
cd validate
blood run
```

This checks the code, runs all tests, builds the app, then opens it and types into it for about a minute. Leave the window alone while it runs. macOS may ask you to allow your terminal under Privacy & Security > Accessibility. To leave out the part that opens the app, run `blood run -- --code`.

To run only the macOS performance checks against the existing `build/Vena.app`, run `blood run -- --limits`.

Run it before each commit. When you add a feature, add its check: a test next to the code in `src/`, and a step in `validate/src/app.blood` if it needs the real app.

## Find your way around

| Folder | What it holds |
|---|---|
| `src/app` | The main loop, state, and commands |
| `src/view` | What the window draws |
| `src/editor` | The text buffer |
| `src/project` | Files, folder tree, search, git, and the saved session |
| `src/terminal` | Shells and terminal panes |
| `src/language` | The language server client |
| `src/system` | File dialogs |
| `validate` | The checks above. It is a separate program and isn't part of the app |
| `bench` | Summarizes timing samples: `blood run < samples.txt` |
