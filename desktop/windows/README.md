# Ophelia Windows build kit

This is source code and a build script, **not a Windows installer or tested Windows application**. It contains the locally customized Quill (documents) and Pitch (presentations) sources and the owner's icons. No other apps are included.

On a Windows x64 machine, install the Rust MSVC toolchain and Visual Studio C++ Build Tools with a Windows SDK. Extract this kit to a short path such as `C:\OpheliaBuild`, open an x64 Visual Studio Developer PowerShell, and run `./build.ps1`. Compilation downloads the dependencies pinned in each Cargo.lock. Keep sufficient free disk space for both Rust builds. The script refuses to overwrite existing candidate packages.

The result is two unsigned portable candidate ZIPs containing Quill.exe and Pitch.exe. These are not installers. No upload, deployment or production update occurs. The macOS-only Ophelia launcher is not included as a Windows executable.

Before offering downloads, test on Windows: launch and taskbar icons, app names, DOCX/PPTX export and reopen, recovery of new unsaved work after a crash, preservation of existing saved files, visible recovery-write errors and retry, and operation on a clean Windows machine (including runtime dependencies). Existing macOS tests do not validate Windows behavior. Keep candidates outside the site's download folder until these checks pass. Local recovery cannot guarantee zero loss.

The supplied source directories retain upstream licences and dependency attribution. Keep the complete source kit alongside candidate builds for audit; retain required third-party notices in any eventual distribution. Copyright notices are not app branding.

## GitHub Actions

This branch builds only Quill/Pitch on Windows x64 runners. The source archive is SHA-256 pinned and includes all customized source and attribution. Jobs have read-only repository permissions. They upload candidate ZIPs to Actions artifacts only; there are no website builds, deployments, releases, tags or production credentials. Download artifacts within 30 days. Windows interactive recovery testing is still required.
