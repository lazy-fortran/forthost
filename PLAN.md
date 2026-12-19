# forthost delivery plan

[DESIGN.md](DESIGN.md) describes the library. Each milestone lands with
headless tests and its first user.

## H1: kinds and proposals

Needed early: fortoffice's Word reader (O0) is built as a kind before its
window, so FortShell can show it unchanged. forthost depends on fortstd and
FortUI only.

- [x] `engine_t`, `kind_t` with the commands of each kind, and the kind
      registry (`forthost_kind`, `forthost_registry`).
- [ ] Proposals: text diff, review per hunk, apply as one undo step.

Acceptance: fortedit's code kind and fortoffice's docx kind implement
`kind_t`, and a scripted proposal
over three files applies only the accepted hunks and undoes in one step.

## H2: extension host

- [ ] Manifest format and declarative extensions.
- [ ] Process extensions over JSON-RPC: commands, snapshots, proposed edits,
      panels. This milestone fixes the manifest and the protocol.
- [ ] The `markdown` extension in forthost-extensions as the first user.

Acceptance: an extension that crashes leaves the host and its documents
intact, and the `markdown` extension works in fortedit and in FortShell.

## H3: agents and models

The assistant and the agents' entry point live in
[forty](https://github.com/lazy-fortran/forty): Forty (character, model loop,
window) and the `forty` command with `forty mcp`, which route each call to the
app that opens the file. forthost provides what they act on.

- [ ] A kind's commands and operations as tools forty can offer, so an app
      needs no tool table of its own.
- [ ] ACP for agent processes hosting Forty.
- [ ] Model routing by privacy tier.

Acceptance: an external agent edits a document through MCP headless, and the
same edit reaches the UI only through a proposal.

## H4: voice and pen intent

Depends on microphone capture as a FortUI platform service.

- [ ] Push-to-talk, voice activity detection, streaming recognition.
- [ ] Target from pointer, pen or cursor position during speech.
- [ ] Dictation versus request.

Acceptance: "shorten this paragraph" spoken with the pointer on a paragraph
produces a proposal for that paragraph.
