# Speed

The numbers of this page were measured on Pharo 14, on an arm64 laptop with
macOS, in December 2026.

## A bibliography of 5,000 references

The time goes from the references in memory to the text of the bibliography. It
has the sorting and the letters after the years. Reading the style is not in it.

| Style | 1,000 references | 5,000 references |
| --- | --- | --- |
| `ieee` | 0.2 s | 0.9 s |
| `modern-language-association` | 0.5 s | 3.0 s |
| `apa` | 0.5 s | 2.6 s |
| `chicago-author-date` | 0.7 s | 3.9 s |

The time grows with the number of references, and not faster.

The references are made by a program: articles, books and chapters with one to
six authors, from 40 family names and 10 given names. So many authors share a
name, and the styles have much to tell apart. This measures again, in an image
that has the group `Conformance`:

```smalltalk
CSLBenchmark library: CSLLibrary default size: 5000
```

Send `report` to the answer.

## A change in a document

A document makes its texts again after a change, because one citation can change
all others. In a document with 1,000 citations, among 5,000 references, the first
text after a new citation takes this time:

| Style | Time |
| --- | --- |
| `ieee` | 0.01 s |
| `apa` | 0.2 s |
| `modern-language-association` | 0.3 s |
| `chicago-author-date` | 0.3 s |

The next texts are there at once, until the next change. **Make all changes
first, and then ask for the texts.**
