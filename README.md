# ArcToDiaUI

Local [DiaTweaks](https://github.com/JaceThings/DiaTweaks) patches to bring Arc Browser UX patterns to Dia.

## Tweaks

- **ArcKeepAlive** — Keep window alive when all tabs close. Reopens a fresh window with the command bar instead of quitting.

## Requirements

- [Dia](https://dia.browser) installed
- DiaTweaks built from source (main branch) for local tweak support:
  ```
  git clone --depth 1 https://github.com/JaceThings/DiaTweaks.git ~/DiaTweaks
  ~/DiaTweaks/install.sh
  ```

## Install

```bash
./deploy.sh
```

Copies tweaks to `~/Library/Application Support/DiaPatches/local/`. Restart Dia to load.
