# Windows builds — 2026-12-17

Quill and Pitch Windows x64 release compilation and executable `--version` startup checks passed. These are unsigned portable previews, not installers. Interactive editing/export/crash-recovery checks on Windows remain pending. The final packages include nested licence notices; the original packaging omission was corrected.

- [Quill download](https://github.com/jeyaprakash2006/Deepthi.work/actions/runs/49922953652/artifacts/17056084557)
- [Pitch download](https://github.com/jeyaprakash2006/Deepthi.work/actions/runs/49922953652/artifacts/17056617988)
- [Build run](https://github.com/jeyaprakash2006/Deepthi.work/actions/runs/49914607764)
- [Verification run](https://github.com/jeyaprakash2006/Deepthi.work/actions/runs/49922953652)

Extract the downloaded ZIPs and open Quill.exe or Pitch.exe from the complete app folder. GitHub artifact downloads require sign-in and are retained for 30 days. Keep the notices with the apps.

The original full-optimization Quill build succeeded. Its lower-optimization fallback was cancelled and is not the linked artifact. All pushed changes are isolated to `build/ophelia-windows`. Main and production were not changed. Desktop catalogue readiness flags still refer to the previously validated Mac packages; Windows interactive recovery validation has not been claimed.
