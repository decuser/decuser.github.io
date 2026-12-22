---
title: CBP — Making roff Easier to Write
tags: unix linux roff groff go cbp
---

GNU roff is a remarkably capable tool for producing technical
documentation. With the ms macros and tbl, it takes surprisingly
little markup to produce beautifully typeset PDFs.

One thing that isn't quite so straightforward is incorporating
literal text and code into a manuscript. Something as simple as
including a shell script can turn into an exercise in escaping
characters and managing fonts.

I wanted the convenience of Markdown's literal text notation
without giving up the capabilities of roff. The result is CBP
(Code Block Preprocessor), a small UNIX filter written in Go.

<!--more-->

### Literal text and code

Initially, I borrowed Markdown's triple-backtick convention for
code blocks. It turned out to be a nightmare to debug. I eventually
abandoned it in favor of something more natural to roff:

- Single backticks delimit inline literal text.
- `.Cs` and `.Ce` delimit literal code blocks.

Consider this excerpt from my guide to setting up UNIX Sixth
Edition, in which the reader compiles two tape conversion utilities:

```roff
.Cs
$ cd v6enb
$ cc -std=gnu89 -Wno-implicit-function-declaration -Wno-implicit-int \
  -Wno-builtin-declaration-mismatch enblock.c -o enblock
$ cc -std=gnu89 -Wno-implicit-function-declaration -Wno-implicit-int \
  deblock.c -o deblock
.Ce
```

Without CBP, explicitly preserving the literal ASCII characters
in typeset output might look something like this:

```roff
.LD
.ft CB
$ cd v6enb
$ cc \N'45'std=gnu89 \N'45'Wno\N'45'implicit\N'45'function\N'45'declaration \N'45'Wno\N'45'implicit\N'45'int \e
  \N'45'Wno\N'45'builtin\N'45'declaration\N'45'mismatch enblock.c \N'45'o enblock
$ cc \N'45'std=gnu89 \N'45'Wno\N'45'implicit\N'45'function\N'45'declaration \N'45'Wno\N'45'implicit\N'45'int \e
  deblock.c \N'45'o deblock
.ft P
.DE
```

The problem should be apparent. Maintaining a manuscript
containing this sort of markup is tedious and error-prone.
With CBP, the commands in the manuscript look exactly like
the commands entered at the terminal.

CBP handles this translation automatically. Here is a small
excerpt from its `src/main.go`:

```go
var literal = strings.NewReplacer(
    `\`, `\e`,
    "'", `\[aq]`,
    "`", `\[ga]`,
    "-", `\N'45'`,
)
```

### Configuration

CBP also handles font selection, point sizes, whitespace preservation,
and wrapping long code lines.

CBP has built-in defaults and reads a personal configuration file
from `~/.config/cbp/cbp.conf` if one exists. An additional configuration
file can be specified using the `-c` option to override these settings
for a particular document or project.

Here is my personal `~/.config/cbp/cbp.conf`, which I used to generate
the PDF:

```ini
# CBP defaults. Point-size offsets are relative to the surrounding text.
inline.font = CB
inline.size-offset = -1
inline.terminal-font = B

block.font = CB
block.size-offset = -1
block.terminal-font = B
block.wrap = true
# Continuation indent is measured in code-character widths.
block.continuation-indent = 2
```

In this configuration, inline literals and code blocks are
typeset in Courier Bold, one point smaller than the surrounding
text. Terminal output uses bold. Long lines in code blocks wrap
with a two-character continuation indent.

The configuration file concerns itself only with the presentation
of literal text and code. Page layout, margins, body typography,
and pagination remain the responsibility of roff.

### A real-world example

Rather than contrive a small demonstration, I used CBP to typeset
my existing guide, *Setting Up UNIX Sixth Edition: An OpenSIMH
Laboratory for Reading Lions*.

I've included three files so you can examine the manuscript, see
the finished product, and reproduce the results yourself:

- [settingupv6.ms](/assets/files/cbp/settingupv6.ms) —
  The roff manuscript, illustrating how CBP's notation fits
  naturally into a substantial technical document.

- [settingupv6.pdf](/assets/files/cbp/settingupv6.pdf) —
  The finished PDF, demonstrating the quality of the typesetting,
  including inline literal text, code blocks, and line wrapping.

- [cbp.conf](/assets/files/cbp/cbp.conf) —
  A copy of my personal configuration file, shown above,
  used to generate the PDF.

With this configuration installed, producing the PDF is simply:

```sh
cbp < settingupv6.ms | groff -t -ms -Tpdf > settingupv6.pdf
```

### Availability

The CBP repository is
hosted on [GitHub](https://github.com/decuser/cbp).

CBP uses only the Go standard library, builds into a standalone
executable, and follows the UNIX tradition of reading from
standard input and writing to standard output.

There is an enormous corpus of existing roff documentation,
and the tools for producing it have matured over decades.
I didn't want another document language. I just wanted to make
roff easier to write.

*post added 2026-12-22 13:00:00 -0600*
