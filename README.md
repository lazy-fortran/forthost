# forthost

The shared library under the lazy-fortran document applications
[fortedit](https://github.com/lazy-fortran/fortedit) and
[FortShell](https://github.com/lazy-fortran/fortshell). It hosts three things:
document kinds, extensions and AI agents. Every change a user or an agent makes
takes the same path through it: a request at a target becomes typed operations
on a document, which apply directly or after review as a proposal.

Status: design. [DESIGN.md](DESIGN.md) describes the library and
[PLAN.md](PLAN.md) the delivery order. There is no code yet.

forthost is MIT licensed ([LICENSE](LICENSE)).
