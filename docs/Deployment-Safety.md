# Deployment Safety and Change Control

## Authorized in this phase

- Read repository files and create planning documents.
- Run the supplied Windows inventory script.
- Read OS/hardware/software metadata.
- Write audit reports to a new, timestamped report directory.

## Not authorized

- Install, uninstall, upgrade, downgrade or activate any software.
- Stop/start/reconfigure services, including Cadence License Manager.
- Change registry values, PATH, environment variables, Windows features, drivers, firewall or network settings.
- Edit license files, server settings, environment license variables or credentials.
- Move, rename, delete or overwrite engineering projects, libraries or user data.
- Run vendor installers or license utilities.

## Sensitive data handling

- Never commit license files, serial numbers, activation codes, passwords, API keys, access tokens or private certificates.
- Do not include full environment-variable values or network credentials in audit reports.
- Review and sanitize reports before uploading them to this repository.
- Commercial installers remain on vendor-controlled distribution channels.

## Change approval

Any future installation/configuration phase requires a separate approval that identifies the exact product, release, target path, license method, expected changes, rollback method and validation test. Make backups before approved changes.
