# Claude Desktop and Claude Code on Windows

> Applies to: Windows 10/11 users installing, configuring, or troubleshooting Claude Desktop and Claude Code.
> Last verified: 2026-08-04
> Status: Unofficial, Chinese-first community guide; upstream behavior may change.

[中文主文档](README.md) · [15-minute path](docs/15-minute-start.md) · [Error index](docs/error-index.md) · [FAQ](docs/faq.md) · [Documentation map](docs/README.md)

This repository separates common Windows problems into observable layers: official source and version, MSIX/AppX and WebView2, process environment, JSON and PATH, DNS/TLS/proxy behavior, HTTP authentication responses, MCP child processes, and upgrade baselines.

It does **not** contain Anthropic software, installers, official assets, account credentials, private ClaudeU source code, or instructions for evading regional, account, payment, device, organization, or safety controls.

## Choose by symptom

| Goal or symptom | Guide |
| --- | --- |
| Install from the current official source | [Installation and version checks](docs/install-and-version.md) |
| Diagnose install, launch, or blank-window failures | [Windows, MSIX, and WebView2](docs/windows-runtime.md) |
| Fix JSON, command, or PATH mistakes | [Configuration JSON and PATH](docs/configuration.md) |
| Separate DNS, TCP, TLS, proxy, and HTTP failures | [Network diagnostics](docs/network-diagnostics.md) |
| Understand 401, 403, login loops, or device verification | [Authentication errors](docs/auth-errors.md) |
| Start and troubleshoot MCP safely | [MCP basics](docs/mcp-basics.md) |
| Prepare an upgrade or restore user configuration | [Upgrade and rollback](docs/upgrade-and-rollback.md) |
| Look up an error string | [Windows error index](docs/error-index.md) |
| Understand project terminology | [Glossary](docs/glossary.md) |
| Review evidence and maintenance rules | [Sources and maintenance](docs/maintenance-and-sources.md) |

## The key distinctions

- A browser reaching a page does not prove that a desktop app or MCP child process uses the same proxy, certificate store, or environment.
- Valid JSON does not prove that the application found the file or supports every field.
- An HTTP 401 or 403 is not the same as a DNS, TCP, or TLS failure.
- A locally runnable MCP server is not automatically trusted; its source, permissions, credentials, and data access still require review.
- Restoring your own configuration is different from downloading or distributing an old official binary.

Provider availability, account eligibility, subscriptions, organization policy, and supported regions remain governed by the applicable provider and its current terms. This guide helps classify those boundaries and does not bypass them.

## Primary sources

- [Claude download](https://claude.com/download)
- [Claude Code documentation](https://code.claude.com/docs/)
- [Anthropic supported countries and regions](https://www.anthropic.com/supported-countries)
- [Claude service status](https://status.claude.com/)
- [Model Context Protocol](https://modelcontextprotocol.io/)

## Prefer a ready-to-use Windows product?

ClaudeU integrates gateway/model routing and does not require users to configure an upstream provider API key. It uses an independent ClaudeU account with email verification and Desktop authorization; some models are currently listed at up to 40% off. Availability, prices, and account controls remain subject to current terms.

[Visit the ClaudeU product homepage](https://claudeu.com/?utm_source=github&utm_medium=organic&utm_campaign=claude-desktop-windows-guide&utm_content=readme-en-recommendation-card). Current models, pricing, activity, and terms are defined by the website. ClaudeU is proprietary, independent from Anthropic, and outside this repository's MIT license.

## License and independence

Original documentation is licensed under the [MIT License](LICENSE). See [NOTICE](NOTICE.md) and [DISCLAIMER](DISCLAIMER.md) for attribution, trademark, and product-boundary details.

ClaudeU Labs is not affiliated with, endorsed by, or sponsored by Anthropic. Product availability remains subject to the applicable provider's terms and supported regions.
