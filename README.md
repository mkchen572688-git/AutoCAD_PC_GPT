# AutoCAD_PC_GPT — Engineering Workstation Deployment Framework

This repository is the controlled deployment and verification workspace for the Windows engineering workstation. It covers the EDA, PCB, SI/PI, RF, FPGA and open-source simulation tools requested by the owner.

## Current phase: inventory and planning only

- Build the software inventory and deployment documentation.
- Run a **read-only** Windows audit and review its output.
- Do **not** install, uninstall, upgrade, activate, reconfigure, or remove any software.
- Do **not** modify Windows services, drivers, registry settings, PATH, environment variables, license settings, or existing engineering projects without separate explicit approval.

## Requested software scope

- Cadence: OrCAD Capture / Allegro 17.4; Cadence License Manager
- RF / SI / PI: Keysight ADS; Cadence Sigrity
- Mentor Graphics products (exact product names and licensed releases to be confirmed)
- PCB fabrication / impedance: Polar Si9000; HQDFM
- FPGA: Xilinx PDM / DocNav 2024.2
- Open-source simulation: Gmsh, CalculiX, FreeCAD FEM, Verilator, GTKWave, OpenEMS, scikit-rf, Qucs-S

## Repository layout

- `docs/Software-Matrix.md` — requested products, purpose, version status and preflight checks
- `docs/Deployment-Safety.md` — change-control and safety boundaries
- `scripts/Invoke-PCReadOnlyAudit.ps1` — Windows inventory script; report-only
- `reports/` — reserved for sanitized audit summaries (do not commit secrets or full sensitive exports)
- `installers/` — reserved for vendor download references only; do not commit commercial installers
- `config-templates/` — sanitized templates only; never store license keys or credentials
- `validation/` — future non-destructive product launch / version / license checks

## Windows audit

Run from a normal PowerShell window; administrator rights are not required:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Invoke-PCReadOnlyAudit.ps1
```

The script writes a new timestamped folder under Documents\Hardware_AI_Agent_Audit. It does not change execution policy, install software, or modify system settings. Review the generated CSV/JSON before sharing; redact hostnames or other identifying details if desired.

## Deployment gate

No installation steps are authorized by this framework yet. Installation order and version compatibility will be finalized only after the audit, license/installer availability review, and confirmation of the exact Mentor product list.
