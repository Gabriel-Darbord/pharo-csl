# Outputs

A document writes plain text until it gets another format:

```text
document format: CSLHTMLFormat new
```

| Format | What it writes |
| --- | --- |
| `CSLPlainTextFormat` | only the text |
| `CSLHTMLFormat` | HTML, with the CSS classes `csl-bib-body` and `csl-entry` of other CSL programs |
| `CSLMarkdownFormat` | CommonMark, with HTML for what it cannot say, such as small capitals |
| `CSLLaTeXFormat` | LaTeX; the links need the package `hyperref` |

The same entry in each of them:

```text
Doe, J. (2024). Rivers & their names. Journal of Maps, 12, 10–25. https://doi.org/10.1000/182
<div class="csl-entry">Doe, J. (2024). Rivers &#38; their <i>names</i>. <i>Journal of Maps</i>, <i>12</i>, 10–25. <a href="https://doi.org/10.1000/182">https://doi.org/10.1000/182</a></div>
Doe, J. (2024). Rivers \& their *names*. *Journal of Maps*, *12*, 10–25. [https://doi.org/10.1000/182](<https://doi.org/10.1000/182>)
Doe, J. (2024). Rivers \& their \textit{names}. \textit{Journal of Maps}, \textit{12}, 10–25. \href{https://doi.org/10.1000/182}{https://doi.org/10.1000/182}
```

`textOf:` answers one citation, `bibliographyEntries` the text of each reference,
and `bibliography` the whole list.

## Links

A DOI, a URL, a PMID and a PMCID become links, in the bibliography and in the
notes. `document isLinking: false` turns them off.

A URL is a link only when it begins with `https://`, `http://` or `ftp://`. Any
other one, such as `javascript:…`, is written as text, for references often come
from somewhere else.

## Lines of the bibliography

A style can ask for a hanging indent, for a number in the margin, or for space
between the entries. These belong to the page and not to the text, so a program
sets them. `document style bibliography` answers what the style says, for
example `attributeAt: 'hanging-indent'`.

## Your own output

A format is an object with one message for each decoration. Make a subclass of
`CSLFormat` and override what your output can show. This is a complete one for
the marks of Pillar:

```text
CSLFormat << #MyPillarFormat package: 'MyProject'

MyPillarFormat >> italic: aString
	^ '\'\'' , aString , '\'\''

MyPillarFormat >> bold: aString
	^ '""' , aString , '""'

MyPillarFormat >> link: aString to: anAddress
	^ '*' , aString , '>' , anAddress , '*'
```

`text:` receives every piece of text. Override it to escape the characters that
mean something in your output. `entry:id:` and `bibliography:layout:` put
something around an entry and around the list.
