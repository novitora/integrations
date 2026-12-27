# Novitora for Claude

Convert, compress, merge and split files while you talk to Claude. This plugin adds the Novitora connector and a skill that tells Claude which tool fits, how to send a file and what to do while a long job runs.

## Use it

Give Claude a public link to your file and say what you need:

- "Turn this drawing into a PDF and give me the link: https://raw.githubusercontent.com/novitora/sample-files/main/files/floor-plan.dwg"
- "This is a scan: https://raw.githubusercontent.com/novitora/sample-files/main/files/scan.pdf. Make it searchable."
- "Merge https://raw.githubusercontent.com/novitora/sample-files/main/files/invoice-march.pdf and https://raw.githubusercontent.com/novitora/sample-files/main/files/invoice-april.pdf, March first."

In Claude Code you can also name a file on your disk. Claude asks Novitora for an upload address and sends the file there with `curl`. A file you attach to a chat does not reach Novitora, so please use a link.

## What you need

A Novitora account. The first time, Claude opens novitora.com, where you sign in and choose the team that pays. Jobs are paid in credits, and a failed job costs nothing.

## Your data

The plugin talks to one server, `mcp.novitora.com`. In Claude Code it also uploads the files you name to `upload.novitora.com`. Novitora fetches the links you give, does the job and returns a download link at `novitorafiles.com`. Uploads and results are deleted after 24 hours, or at once when you ask. The plugin itself stores nothing and runs no code of its own.

[Privacy](https://novitora.com/privacy) · [Terms](https://novitora.com/legal/api-terms) · [Documentation](https://novitora.com/docs/mcp) · [support@novitora.com](mailto:support@novitora.com)

## Work on it

`npm run lint`, `npm test` and `npm run build` need Node.js 24 and no packages. The test compares the tools and options that the skill names with `tests/tools.json`, the list of our server. When the server gets a new tool, change that file first.
