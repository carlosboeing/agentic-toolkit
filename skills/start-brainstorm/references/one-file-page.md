# One-file page

Read this when a page is about to be offered, or the user asks for one.

## When to offer it

Start with a text sketch. Offer a page as its own counted question, and only when a look, layout, or flow is being decided, or when the user asks to see the whole board.

## What it is

- One HTML file with inline styles and script.
- No server and no network requests: no remote fonts, scripts, images, or analytics.
- It follows the system's light or dark setting.

## Where to write it

Write to the harness's scratch folder when it names one, otherwise to a folder made with `mktemp -d`. Name the file `<topic>-<n>.html`. `<topic>` is a short lowercase name for the session with hyphens between words, and `<n>` counts pages from 1.

## When to keep it

Keep a page when the user says to, or when the record links to it. Move it to the assets folder beside the record, in a subfolder named `<record date>-<topic>`, following the project's assets convention. A page for a record held in private working memory never goes into a public tree.

## How to open it

| System | Command |
|---|---|
| macOS | `open <path>` |
| Linux | `xdg-open <path>` |
| Windows | `start "" <path>` |

Always print the absolute path as well. If the command fails or the session is remote, the printed path is the result.

## Choices and paste-back

A page carries the choices for the one open question. The user ticks one and presses Copy. Show the same text in a visible box too, so it can be selected by hand if the clipboard is blocked.

The copied text is plain: a first line naming the page, then one `key: value` line per choice.

```text
brainstorm-page: <topic>-<n>
<key>: <value>
```

Treat a pasted block as the answer to the open question. A page does not change that question or its count.

## Whiteboard page

A whiteboard page renders the record's current state: where the session started, the ideas on the table, the working goal, and what is parked. It asks nothing. Produce it on request, or offer it at a play-back in a deep session. An offer is a counted question.
