<div align="center">

<img src="assets/heart.png" width="150" alt="A pink pixel heart with a smile">

# cuteheart

**Your code has a crush on you.**

A pink Neovim config with a little pixel heart<br>
that smiles, sleeps, and gets sad when your code has errors 💗

![Neovim](https://img.shields.io/badge/Neovim-0.12%2B-c2255c?logo=neovim&logoColor=white)
![Lua](https://img.shields.io/badge/made%20with-Lua-7f45a8?logo=lua&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-1f6e64)
![Status](https://img.shields.io/badge/status-still%20beating-d6336c)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/start-night.png">
  <img src="assets/start-day.png" width="800" alt="Start screen with the heart, a menu and a note for today">
</picture>

</div>

---

## What is this?

cuteheart is a complete Neovim setup in pink: language servers, completion, fuzzy search,
git and an undo history. There is also a big faint heart **behind your code**, and it
cares. Break something and it cries. Fix it and it smiles again. And if you start Neovim
in the middle of the night, it is already asleep and tells you to do the same.

<div align="center">
<img src="assets/moods.png" width="800" alt="The four moods of the heart: happy, sad, asleep and holiday">
</div>

- 💕 **Hearts float up when you save.** You earned them.
- 💌 **A little note** waits on the start screen every time. You can add your own.
- 🌸 **Copied text blushes** for a moment, so you know it worked.
- 💗 **Hearts instead of a percentage** show how far you are in the file.
- 🎀 **The same pink everywhere:** Telescope, Trouble, lazygit, Lazy, Mason and more.
- 🎅 **A Santa hat** from 6 December to 6 January.

Too sweet? You can switch off every decoration, see [Settings](#%EF%B8%8F-settings).

---

## Kiss and Cherry

There are two variants. **Kiss** is light and comes with the morning, **Cherry** is dark
and takes over at 18:00. `\k` switches them whenever you like.

| Kiss | Cherry |
|:---:|:---:|
| ![Code in Kiss](assets/code-kiss.png) | ![Code in Cherry](assets/code-cherry.png) |

<details>
<summary><b>More pictures</b></summary>
<br>

**Finding files**

![Finding files in Cherry](assets/telescope-files.png)

**Lazygit**

![Lazygit in Cherry](assets/lazygit.png)

**Palette**, from [`lua/cuteheart/palette.lua`](lua/cuteheart/palette.lua)

![Colors of Kiss and Cherry](assets/palette.png)

</details>

<sub>These are the design pictures cuteheart was built from. The real thing looks almost the
same, but small details, like the place of the heart or the font, can differ.</sub>

---

## 📦 Installation

It moves into its own folder, so your current config stays as it is:

```console
git clone https://github.com/qeekuu/cuteheart.git ~/.config/cuteheart
NVIM_APPNAME=cuteheart nvim
```

The first start downloads the plugins and language servers. Give it a few minutes before
you close Neovim. Good time for a tea ☕ `:Mason` shows what is still being installed.

### Which command opens it

Plain `nvim` still opens your old config. Pick one of these lines and add it to your
`~/.bashrc` or `~/.zshrc`, then open a new terminal.

**Option 1: `nvim` opens cuteheart.** Good if you want to use it every day:

```bash
export NVIM_APPNAME=cuteheart
```

Your old config is still there. `NVIM_APPNAME=nvim nvim` opens it once, and removing the
line brings it back for good. If you start Neovim from the system menu and not from a
terminal, it may still open the old one.

**Option 2: a separate `cuteheart` command.** Good if you only want to try it:

```bash
alias cuteheart='NVIM_APPNAME=cuteheart nvim'
```

Then `cuteheart file.lua` opens cuteheart, and `nvim file.lua` opens your old config.

Both configs keep their own plugins, language servers and undo history, so they do not
get in each other's way.

### What you need

- **Neovim 0.12** or newer
- **git**, **curl**, **tar**, **unzip** and a **C compiler**
- **[tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)** 0.26.1 or newer
- **Node.js** with npm, for several language servers
- **[ripgrep](https://github.com/BurntSushi/ripgrep)**, for searching in files
- a **[Nerd Font](https://www.nerdfonts.com/)**, or the hearts turn into sad little boxes
- a terminal with **truecolor**. 256 colors work too, but without the heart behind the code.

cuteheart is made and tested on Linux.

### Languages

These work out of the box: **Lua, C, C++, Python, JavaScript, TypeScript, HTML, CSS**.
Some others need a friend:

| Language | What it needs |
|---|---|
| ☕ Java | Java 21 or newer |
| 🎯 C# | .NET 10 SDK |
| 🦀 Rust | `rustup component add rust-analyzer clippy` |
| 🧪 Scala | [Coursier](https://get-coursier.io/), then `:MetalsInstall` |
| 📄 LaTeX | a TeX distribution with `latexmk` |
| 🪿 [Goose](https://aardappel.github.io/goose/) | `goose` in your `PATH` |

And for the git window, install [lazygit](https://github.com/jesseduffield/lazygit).

---

## 🎹 Keys

`<leader>` is `\`. Press it and wait a moment, and a popup shows what can follow.

### 🔍 Find

| Key | What it does |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fg` | Search in files |
| `<leader>fb` | Open buffers |
| `<leader>fe` | File browser |
| `Ctrl+f` | File tree |

### 🧠 Code

| Key | What it does |
|---|---|
| `gd` | Go to definition |
| `gh` | Show docs |
| `ge` | Show error details |
| `<leader>t` | Problems |
| `<leader>T` | TODO list |
| `<leader>u` | Undo history |
| `<leader>git` | Lazygit |

### ✏️ Edit

| Key | What it does |
|---|---|
| `Tab` | Accept the completion |
| `Ctrl+Space` | Open the completion |
| `Alt+Up/Down` | Move lines |
| `Alt+h/j/k/l` | Move between windows |
| `ysiw"`, `cs"'`, `ds"` | Add, change, delete quotes or brackets around text |
| `\ll`, `\lv` | LaTeX: compile, open the PDF |

### 🤖 Copilot

| Key | What it does |
|---|---|
| `Ctrl+l` | Accept the suggestion |
| `Alt+n`, `Alt+p` | Next, previous suggestion |
| `Alt+d` | Dismiss the suggestion |

---

## ⚙️ Settings

They are all in [`lua/cuteheart/config.lua`](lua/cuteheart/config.lua):

| Setting | Default | What it does |
|---|---|---|
| `variant` | `"auto"` | `"auto"` follows the time of day, `"kiss"` or `"cherry"` keeps one |
| `heart_behind_code` | `true` | The big faint heart. `:CuteheartMascot` switches it until you close Neovim. |
| `moods` | `true` | That heart is sad while the file has errors |
| `save_hearts` | `true` | Hearts float up when you save |
| `yank_flash` | `true` | Copied text turns pink for a moment |
| `start_screen` | `true` | The screen with the heart |
| `holidays` | `true` | Santa hat and holiday notes |
| `notes_file` | `"notes.txt"` | Your own notes for the start screen |

### 💌 Your own notes

```console
cd ~/.config/cuteheart
cp notes.example.txt notes.txt
```

Write one note per line. They join the ones that are already there. Git ignores the
file, so your love letters stay private.

---

## 🩹 Good to know

- **GitHub Copilot is included.** It works after you sign in with `:Copilot setup`, and then
  sends parts of your code to GitHub. If you do not want it, delete the `github/copilot.vim`
  block in `lua/plugins/completion.lua`.
- **In Mason, update servers one by one with `u`.** `U` updates all of them, also the C# server,
  and its newer versions need .NET 11.
- **Colors look wrong in tmux?** Add `set -as terminal-features ",*:RGB"` to `~/.tmux.conf`.
- **Breaking up?** Remove the line from your `~/.bashrc` or `~/.zshrc` and delete `~/.config/cuteheart`, `~/.local/share/cuteheart`,
  `~/.local/state/cuteheart` and `~/.cache/cuteheart`. No hard feelings 💔

---

## License

[MIT](LICENSE). The plugins are downloaded separately and have their own licenses.

<div align="center">

**Commit first, then go hug someone.** 💗

</div>
