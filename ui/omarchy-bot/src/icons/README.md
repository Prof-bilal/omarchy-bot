# Plugin icons

Brand marks for the plugin marketplace, from [Simple Icons](https://simpleicons.org)
(CC0 1.0). Each file is the upstream monochrome SVG with a `fill` added to the root
element so it reads on both the dark and light Omarchy palettes.

| file | plugin | brand colour |
| --- | --- | --- |
| `gmail.svg` | Gmail | `#EA4335` |
| `imap.svg` | Email (IMAP/SMTP) — Thunderbird mark | `#5B9BFF` |
| `github.svg` | GitHub | `#9BA3AE` |
| `postman.svg` | Postman | `#FF6C37` |
| `linear.svg` | Linear | `#5E6AD2` |
| `vercel.svg` | Vercel | `#A1A1AA` |
| `slack.svg` | Slack | `#E01E5A` |
| `discord.svg` | Discord | `#5865F2` |
| `notion.svg` | Notion | `#A6A6AD` |
| `drive.svg` | Google Drive | `#4285F4` |
| `files.svg` | Local files — Files mark | `#22D3EE` |
| `gcal.svg` | Google Calendar | `#4285F4` |
| `stripe.svg` | Stripe | `#635BFF` |
| `youtube.svg` | YouTube | `#FF0000` |
| `rss.svg` | RSS & newsletters | `#FFA500` |
| `plausible.svg` | Plausible | `#5850EC` |

To add a plugin: drop `<id>.svg` here, add it to `../resources.qrc` as
`icons/<id>.svg`, and the page will pick it up from the plugin `id`.
