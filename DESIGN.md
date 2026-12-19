# forthost design

forthost sits between [FortUI](https://github.com/lazy-fortran/fortui) and the
applications. An engine reads, edits and writes one file format without UI. A
document kind is an engine plus its FortUI view.

## Change path

```
request ──► target ──► operations ──► proposal ──► apply (one undo step)
```

| Step | Values |
|---|---|
| Request | key, command palette, menu, voice, pen, agent, extension |
| Target | source span, page region, cell range, slide, strokes inside a lasso |
| Operations | typed edits a document kind accepts: patch a span, set a cell, insert a slide |
| Proposal | a change shown as a diff and accepted or rejected per hunk (contiguous change). Model and agent edits always go through it, plain commands apply directly. |

## Contents

| Part | Role |
|---|---|
| Engine and kind interface | Abstract types that every document kind implements (below) |
| Kind registry | Maps a file type to the kind that opens it |
| Proposals | Diff, review per hunk, apply as one undo step |
| Extension host | Loads extensions, runs process extensions, routes their requests |
| Intent capture | Target from selection, pointer or pen, request from key, voice or pen |
| Voice | Push-to-talk, voice activity detection, streaming speech recognition on a configured local endpoint, dictation versus request |
| Model routing | Chooses a model endpoint by the document's privacy tier (public, internal, confidential), local only for confidential documents |
| Agents | Through [forty](https://github.com/lazy-fortran/forty): Forty and `forty mcp` act on a kind's commands and operations; ACP for agent processes |

Commands, key maps and the palette belong to FortUI.

## Engine and kind interface

```fortran
type, abstract :: engine_t
contains
    procedure(open_i),     deferred :: open        ! file -> document
    procedure(save_i),     deferred :: save
    procedure(context_i),  deferred :: context     ! target -> text with anchors
    procedure(ops_i),      deferred :: operations  ! typed edits it accepts
    procedure(propose_i),  deferred :: propose     ! edits -> proposal and diff
    procedure(apply_i),    deferred :: apply       ! chosen hunks, one undo step
    procedure(cmds_i),     deferred :: commands    ! FortUI commands it offers
end type

type, abstract, extends(engine_t) :: kind_t
contains
    procedure(view_i),     deferred :: view        ! draws one FortUI frame
end type
```

`context` returns the target as text with anchors back into the document, so a
model reads source and structure instead of screenshots. An engine runs without
a window, so a headless process can serve every document kind to an agent
over MCP. FortUI opens window and GPU libraries only at run time, so a headless
process needs neither.

## Kinds and hosts

A kind declares commands in FortUI's command registry and accepts targets, but
binds no keys or gestures of its own. The host binds them:

| Host | Kinds | Binding of commands |
|---|---|---|
| Standalone applications: `fortoffice`, `fed`, `fortphoto` | one or a few | Menu bar and toolbars (classic) or command bar (Fluent), the usual shortcuts, on FortUI's application shell |
| FortShell | every registered kind | Its document-centric grammar: typing starts a request, a tap starts voice, the pen writes, a command palette, no chrome |

The same file opens as the same kind with the same view and operations in
either host.

## Extensions

| Extension type | Contents | Mechanism |
|---|---|---|
| Declarative | Grammars, highlight queries, themes, snippets, key maps, language server and formatter commands | TOML and data files |
| Process | Language servers, previews, linters, agents, project tools | Child process speaking JSON-RPC over standard input and output |
| Built in | Code on the typing path, such as modal editing | Fortran module compiled into the host that lists it |

An extension's manifest names the kinds it contributes to (`code`, `page`,
`sheet`, ...) and the protocol version it needs. A host loads the extensions
whose kinds it offers. In the browser, `fortshell serve` runs process
extensions on the server and the page reaches them over HTTP.

## Users

| Repository | Uses |
|---|---|
| [fortedit](https://github.com/lazy-fortran/fortedit) | Kind interface (implements the code kind), extension host, proposals, ACP and MCP |
| [fortoffice](https://github.com/lazy-fortran/fortoffice) | Kind interface, implemented by its docx, WYSIWYM page, sheet and slide kinds, and a standalone host |
| [fortphoto](https://github.com/lazy-fortran/fortphoto) | Kind interface, implemented by its photo kind, and a standalone host |
| [FortShell](https://github.com/lazy-fortran/fortshell) | Everything. Conversation, jobs and listening without push-to-talk are its own. |

The full split of repositories is in FortShell's
[documents-and-ai.md](https://github.com/lazy-fortran/fortshell/blob/main/docs/documents-and-ai.md).
