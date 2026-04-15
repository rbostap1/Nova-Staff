# Nova-Staff

Nova-Staff is a FiveM resource that shows which staff members are online and gives players a compact incident report HUD.

## Features

- `/onlinestaff` shows an always-on-top, compact staff HUD.
- `/nreport` opens a small report form for bugs, player incidents, and other issues.
- Reports are sent to a Discord channel through a webhook configured in `config.lua`.
- Staff lookup uses the `Badger_Discord_API` export and compares each online player's Discord roles against your configured staff role IDs.

## Requirements

- `Badger_Discord_API` must be installed on the server.
- `Badger_Discord_API` should start before `Nova-Staff` so the export is available.
- Players need to have Discord identifiers connected in FiveM for staff lookup and report embeds.

## Install

1. Copy the `Nova-Staff` folder into your FiveM resources directory.
2. Configure `config.lua` with your staff role IDs and Discord webhook URL.
3. Make sure `ensure Badger_Discord_API` appears before `ensure Nova-Staff` in your server config.
4. Add `ensure Nova-Staff` to your server config.

## Configuration

- `Config.StaffCommand` controls the staff HUD command.
- `Config.ReportCommand` controls the incident report command.
- `Config.Badger.StaffRoleIds` should contain the Discord role IDs that count as staff.
- `Config.Badger.GuildId` is optional and only needed if your Badger setup uses a guild-specific export call.
- `Config.Discord.WebhookUrl` is where incident reports are posted.
- `Config.ReportCategories` controls the report form options.
- `Config.Hud.AutoHideMs` controls how long the staff HUD stays visible before closing automatically.

## Notes

- The HUD is intentionally minimal and does not use full-screen panels or heavy borders.
- The staff list only shows players who are online and match one of the configured staff role IDs.
- The report form is compact and hides itself after a successful submission.
