# QB Studio

> VS Code fork for quantitative trading — QB Platform's official IDE

QB Studio is a clean fork of [VS Code](https://github.com/microsoft/vscode) with:
- QB Platform branding (no Microsoft telemetry)
- [Open VSX Registry](https://open-vsx.org) for extensions
- Stable + Insider (daily) release channels
- Windows (.exe, .msi, .zip) and macOS (.dmg, .zip) builds via GitHub Actions

---

## Download

| Channel | Windows | macOS |
|---------|---------|-------|
| **Stable** | [x64 .exe](https://github.com/QB-Platform/qb-studio/releases/latest) · [ARM64](https://github.com/QB-Platform/qb-studio/releases/latest) · [.zip](https://github.com/QB-Platform/qb-studio/releases/latest) | [Universal .dmg](https://github.com/QB-Platform/qb-studio/releases/latest) · [arm64](https://github.com/QB-Platform/qb-studio/releases/latest) · [x64](https://github.com/QB-Platform/qb-studio/releases/latest) |
| **Insider** | [x64 .exe](https://github.com/QB-Platform/qb-studio/releases/tag/insider-latest-windows) | [arm64 .dmg](https://github.com/QB-Platform/qb-studio/releases/tag/insider-latest) |

Or use the download page: `download-page.html`

---

## Build (Locally)

```bash
# Prerequisites: Node.js 20+, Python 3.11+, git, jq (macOS: brew install jq)

# Stable build
./build.sh stable

# Insider build
./build.sh insider
```

## Build via GitHub Actions

Push a tag to trigger stable releases:
```bash
git tag v1.0.0
git push origin v1.0.0
```

Insider builds run automatically every day at 02:00 UTC.

---

## Channels

| Channel | Tag | Purpose |
|---------|-----|---------|
| **Stable** | `v1.0.0` | Production — tested |
| **Insider** | `insider-latest` | Daily — latest features, may be unstable |

---

## Structure

```
QB-Studio/
├── product.json              # Branding: name, bundle ID, gallery, etc.
├── prepare_vscode.sh         # Clone VS Code + apply patches
├── build.sh                  # Main build entry point
├── patches/                  # .patch files applied to VS Code source
│   ├── disable-telemetry.patch
│   ├── binary-name.patch
│   ├── stable/               # Stable-only patches
│   ├── insider/              # Insider-only patches
│   ├── osx/                  # macOS-specific patches
│   └── windows/              # Windows-specific patches
├── icons/                    # QB Studio icons (.icns, .ico, .png)
├── build/
│   ├── osx/package.sh        # macOS .dmg packaging + notarize
│   └── windows/package.sh    # Windows .exe/.msi/.zip packaging
├── .github/workflows/
│   ├── stable-macos.yml      # macOS x64 + arm64 → GitHub Release
│   ├── stable-windows.yml    # Windows x64 + arm64 → GitHub Release
│   ├── insider-macos.yml     # Daily macOS insider
│   └── insider-windows.yml   # Daily Windows insider
└── download-page.html        # Drop into your website
```

---

## Adding to Your Website

1. Copy `download-page.html` to your site
2. Update GitHub release URLs to match your org/repo
3. Done — links auto-point to latest release artifacts

---

## License

VS Code core: [MIT](https://github.com/microsoft/vscode/blob/main/LICENSE.txt)
QB Studio patches & branding: MIT
