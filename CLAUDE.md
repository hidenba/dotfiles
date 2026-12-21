# Dotfiles - Arch Linux (tromania)

## Overview

GNU Stowによるdotfiles管理リポジトリ。Arch Linux + Niri (Wayland) 環境の設定を別PCに復旧するためのもの。

## Architecture

- **GNU Stow**: ユーザー設定をシンボリックリンクで管理。`~/.dotfiles/` がStowディレクトリ、`$HOME` がターゲット
- **install.sh**: パッケージインストール・システム設定・サービス有効化を5フェーズで自動化
- **etc/**: `/etc/` 以下のシステム設定（Stow対象外、install.shで `sudo cp` 管理）

## Stow Packages

| Package | Target | Contents |
|---------|--------|----------|
| `shell/` | `~/` | `.zshrc`, `.zshenv`, `.gitconfig` |
| `alacritty/` | `~/.config/alacritty/` | `alacritty.toml` |
| `niri/` | `~/.config/niri/` | `config.kdl` (WM設定、3モニター、ワークスペース) |
| `waybar/` | `~/.config/waybar/` | `config.jsonc`, `style.css`, メニューXML |
| `pipewire/` | `~/.config/pipewire/` | ノイズキャンセリング設定 |
| `obs/` | `~/.config/obs-studio/` | virtualcam-toggle.py |
| `mako/` | `~/.config/mako/` | 通知デーモン設定 |
| `fuzzel/` | `~/.config/fuzzel/` | アプリランチャー設定 |
| `swaylock/` | `~/.config/swaylock/` | ロック画面設定 |
| `xremap/` | `~/.config/xremap/` | Emacsキーバインド + CapsLock→Ctrl |
| `fcitx5/` | `~/.config/fcitx5/` | 日本語入力(Mozc)設定 |
| `gtk/` | `~/.config/gtk-3.0/`, `~/.config/gtk-4.0/` | GTKダークモード設定 (Adwaita:dark) |
| `wayland-flags/` | `~/.config/` | Chrome/Electron/Slack/Notion Waylandフラグ |
| `git/` | `~/.config/git/` | global ignore |
| `systemd-user/` | `~/.config/systemd/user/` | obs-meet-bridge.service |
| `desktop-entries/` | `~/.local/share/applications/` | com.anthropic.Claude.desktop (gnome-libsecretフラグ付きオーバーライド), browser-dispatch.desktop (http/httpsハンドラー) |
| `scripts/` | `~/.local/bin/` | カスタムスクリプト群 |
| `role-work/` | `~/.config/niri/`, `~/.config/waybar/` | 仕事ユーザー (hidenba) 専用の自動起動・waybarモジュール |
| `role-home/` | 同上 | 個人/ゲームユーザー (hidenba-home) 専用。Steamはこちら |

## Key Commands

```bash
# Stow操作（~/.dotfiles/ で実行）
stow --restow --target="$HOME" <package>   # パッケージ展開/再展開
stow --delete --target="$HOME" <package>    # シンボリックリンク削除
stow --simulate --target="$HOME" <package>  # ドライラン

# パッケージリスト更新
pacman -Qen | awk '{print $1}' > packages/pacman.txt
pacman -Qm  | awk '{print $1}' > packages/aur.txt
```

## Instructions for Claude

- 作業前に必ず `README.md` を全文読み、手順・設計意図を完全に把握してから着手すること
- 手順が複数ステップにまたがる場合（例: YubiKey設定はLUKS FIDO2登録とPAM U2F登録の両方）、すべてのステップを確認してから「完了」と判断すること

## Conventions

- 新しいアプリの設定を追加するときは、Stowパッケージとしてディレクトリを作る（例: `newapp/.config/newapp/config`）
- `/etc/` 以下のシステム設定は `etc/` ディレクトリに置き、install.shの `phase_system` に追記
- `u2f_keys` やシークレット情報はGitに含めない
- `fstab`, `grub` のUUIDはPC固有なので手動対応
- ユーザーごとに違う設定は `role-work/` / `role-home/` に置く (`install.sh [work|home]`)。共通ファイルに `/home/hidenba` を直書きしない (`~`, `$HOME`, `%h` を使う)
- 仕事関係 (Slack, VPN, 業務シークレット, Chrome Profile 1) は hidenba のみ。Steam と個人用 Chrome (Default, TOKIMEKI / X) は hidenba-home のみ

## Environment

- **Host**: tromania
- **OS**: Arch Linux (systemd-boot → GRUB, LUKS + LVM + Btrfs)
- **WM**: Niri (Wayland scrollable tiling)
- **Monitors**: 3x LG 4K (DP-4 center 144Hz, DP-5 above center, DP-6 left)
- **GPU**: NVIDIA (nvidia-drm, proprietary driver)
- **Shell**: zsh
- **Terminal**: Alacritty
- **IME**: Fcitx5 + Mozc
- **Audio**: PipeWire + RNNoise
