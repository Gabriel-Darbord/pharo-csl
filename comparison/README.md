# Comparison with citeproc-js

The same document is written twice in 200 styles, by this library and by
[citeproc-js](https://github.com/Juris-M/citeproc-js) 2.5.0, and the texts are
compared. citeproc-js runs from its npm package. It is used as a black box:
nothing of it is copied, read or translated.

## Result

The document has 195 citations and a bibliography of 300 references, which makes
96,505 texts in the 200 styles. 90,787 of them, 94 of 100, look the same: the
same characters in the same look, with italics, bold, small capitals, raised
letters and blocks.

[differences.txt](differences.txt) lists all others. A test fails when a text
differs that is not in this list, or when one of the list no longer differs.
Each line has the style, the cause and the number of texts. The sections below
explain each cause, with the sentence of the
[CSL 1.0.2 specification](https://docs.citationstyles.org/en/stable/specification.html)
that decides.

## Run it

The styles, the locales and the official tests are not in this repository, see
[Tests](../docs/testing.md#the-files-of-the-csl-project). With `CSL_DATA` as
their directory:

```bash
npm install --prefix /tmp/citeproc citeproc@2.5.0
NODE_PATH=/tmp/citeproc/node_modules \
  node comparison/write_with_citeproc.js "$CSL_DATA" "$CSL_DATA/citeproc"
```

Then run `CSLComparisonTest` in an image that was started with `CSL_DATA` in its
environment. To look at one style:

```text
comparison := CSLComparison
	directory: CSLData repositoryDirectory / 'comparison'
	data: CSLData fromEnvironment.
comparison differencesIn: 'apa'
```

`comparison linesFor: 'apa'` answers what differences.txt should have for the
style. A difference that nobody has explained yet has the cause `unexplained`.

## The styles

[styles.txt](styles.txt) names 200 independent styles of the
[styles repository](https://github.com/citation-style-language/styles) at commit
`e49c8ee83e9a3ca08936010dcba24f6dc3987c20`. This rule was written before the
first run, and `select_styles.py` applies it:

1. The styles that Zotero brings along, as
   [zotero/bundled-styles](https://github.com/zotero/bundled-styles) lists them,
   when they are in the styles repository.
2. The styles with the most dependent styles, until there are 100. Each dependent
   style stands for a journal, so this is a measure of use. Styles with the same
   number are taken in the order of their names.
3. All other independent styles in the order of their names, from which 100 are
   taken at equal distances.

## The references

[references.json](references.json) has 300 real references from public sources.
The id of each one says where it is from:

- `doi:…`: the metadata that the publisher gave to Crossref or DataCite, as
  https://doi.org answers it in the CSL-JSON form. The DOIs come from OpenAlex:
  the most cited works for a type and a language.
- `wikidata:Q…`: an entry of Wikidata, for the types that have no DOI, such as
  films, laws, songs and newspaper articles. Wikidata has names in one piece.
  They are split before the last word.

These metadata are free of rights (CC0, or facts without protection).
`gather_references.py` collected them. It keeps the variables of CSL and changes
no text, so mistakes of the sources are in there too.

[document.json](document.json) has the citations. `make_document.py` made them:
each reference is cited, alone or with others, with and without a page, once,
twice in a row, or again after a while.

## Causes that the program finds

Some differences are the same in many styles. The program takes a property away
from both texts, such as the case of the letters. When they are equal then, this
property is the cause. Causes that come together are written with a `+`.

In the examples, the first line is of citeproc-js and the second one of this
library.

### case

```text
An Analysis Of The Behavior Of A Class Of Genetic Adaptive Systems
An Analysis of the Behavior of a Class of Genetic Adaptive Systems
```

- Title case: "In both cases, stop words are lowercased, unless they are the
  first or last word in the string, or follow a colon."
- "The stop words are listed in the CSL Schema file `stop-words.json`."
  citeproc-js has another list.
- citeproc-js gives some terms at the start of an entry a capital, and writes a
  family name in large letters small when it stands in small capitals. The
  specification asks for neither.

### marks

```text
[41]
[41] .
```

Full stops, commas, colons, semicolons and the spaces around them. The
specification says nothing about most marks that meet. This library follows the
tables of the official tests `punctuation_FullMontyPlain` and
`punctuation_FullMontyQuotesIn`. Where the specification says something, it
decides:

- `after-collapse-delimiter` "specifies the cite delimiter to be used *after* a
  collapsed cite group". It does not stand after a single cite.
- `strip-periods`: "any periods in the rendered text are removed".
- "Affixes are only rendered if the element produces output." The affixes of
  `cs:names` therefore stand around a text of its `cs:substitute` too, as in
  "Judas: , 2011" of karger-journals-author-date.

### look

```text
Page M. J. *et al.*, in small capitals as a whole
Page M. J. *et al.*, with small capitals for the name only
```

The element `cs:name` "can be used to describe the formatting of individual
names, and the separation of names within a name variable". Its formatting holds
for each name, and not for "et al." or for the text between the names.

citeproc-js also writes titles in Chinese and Japanese characters without
italics. The attribute `font-style` "Sets the font style", for any script.

### spaces

A space that breaks or does not break a line, such as the one in "y Gasset", and
spaces at the edges of a block or a substitute. The specification does not name
them.

### quotes

```text
““Rhind Mathematical Papyrus.””
“‘Rhind Mathematical Papyrus.’”
```

Quotation marks inside a title become those of the language, the inner ones
inside other quotation marks. The official tests of the group `quotes` ask for
this, also when the title has curly ones.

### address

citeproc-js writes `%3C` for the `<` in some DOIs. The specification has no such
rule, and this library writes the DOI as it is. A link has the encoded form in
its address.

### order

```text
(Bruner 1986, 1973; Wasserman & Faust 1994)
(Bruner 1986; Wasserman & Faust 1994; 1973)
```

citeproc-js puts cites without names together, or after a cite with names. Cites
are grouped only "with identical rendered names", and a cite without names has
none. Without a sort key, or when all keys are equal, cites "appear in the order
in which they are cited".

### language

```text
Oyaizu Makoto, “Studies on Products of Browning Reaction
Makoto Oyaizu, “Studies on Products of Browning Reaction
```

citeproc-js looks at the language of the reference: for Japanese, Chinese and
Vietnamese it writes the family name first, without a comma. The specification
looks at the script of the name: "names written in Asian scripts are always
displayed with the family name preceding the given name". A name in Latin
letters is written as any other.

To find this cause, citeproc-js writes the document a second time, with the
language of these references changed to German. `language` is the cause when this
second text is the same as the one of this library. When both texts of
citeproc-js differ from it, the line has the other cause too, such as
`language+case`. When the language changes nothing, it is no cause.

### empty

citeproc-js writes `[CSL STYLE ERROR: reference with no printed form.]` when a
citation has no text. This library writes an empty text.

## Causes that a person found

The lines of these causes also have the places of the texts: `c12` is the
twelfth citation, and `12` the twelfth entry of the bibliography.

### display

"The `display` attribute […] may be used to structure individual bibliographic
entries into one or more text blocks." journal-of-aoac-international has one in
the middle of a group. citeproc-js makes no block there.

### escape

revista-portuguesa-de-arqueologia writes `&amp;#8211;` where it means a dash. In
XML this is the text `&#8211;`. This library writes that text, and citeproc-js a
dash. It is a mistake of the style.

### label

```text
Estrategias de comunicación política no. 33–52
Estrategias de comunicación política 33–52
```

A label without its variable: "The term is only rendered if the selected
variable is non-empty."

### cite-group

```text
(Anon 2022; Anon 1990b; Perdew et al. 1996)
(Anon 2022, 1990b; Perdew et al. 1996)
```

"The comparison is limited to the output of the (first) `cs:names` element, but
includes output rendered through `cs:substitute`." So two cites with "Anon" as a
substitute are one group.

### repeated

```text
Anon, 1999 The Matrix.
———, 1999 The Matrix.
```

The same for `subsequent-author-substitute`. The official test
`name_SubsequentAuthorSubstituteSingleField` replaces a substitute as well.

### match

african-online-scientific-information-systems-harvard and acta-paediatrica test
several types without the attribute `match`. The default is "all": "element only
tests "true" when all conditions test "true" for all given test values". A
reference has one type, so the test never holds. citeproc-js takes "any" there.

### no-locator

```text
“[…]流行病学特征分析,” in 中华流行病学杂志, no. 02, 2020, 41
“[…]流行病学特征分析,” in 中华流行病学杂志, vol. 41, no. 02, 2020
```

The condition `locator` "Tests whether the locator matches the given locator
types". For citeproc-js `locator="page"` also holds in the bibliography, and for
a cite without a locator. The styles of Chicago and of Oxford Journals then leave
out the page or the label of the volume, or write the volume twice.

### old-years

survey-of-ophthalmology numbers its bibliography by author and date. Works
without an author come by their date. This library puts the years 380 and 451
first, and citeproc-js puts them last. The numbers of the works between them
differ, in the citations too.

### twice

ritid and international-affairs write the locator in two places at once. This
library writes both, for `cs:text` with a variable "renders the text contents of
a variable" each time. citeproc-js leaves one out.

### group

ritid writes "ibid." in a group with the locator. Without a locator the whole
group is empty: "`cs:group` and its child elements are suppressed if a) at least
one rendering element in `cs:group` calls a variable (either directly or via a
macro), and b) all variables that are called are empty." The official test
`group_SuppressValueWithEmptySubgroup` says the same of groups inside a group.
It is a mistake of the style.

### et-al

```text
OpenAI – Achiam, Josh – … Zoph, Barret (2023)
OpenAI – Achiam, Josh – Adler, Steven – … Zoph, Barret (2023)
```

- `et-al-use-last` of czech-journal-of-international-relations shows the first
  three names and the last one, "when the original name list has at least two
  more names than the truncated name list".
- cahiers-du-centre-gustave-glotz sets no limit for the names of its
  bibliography. This library writes them all.

### given-names

```text
(Gross, E.P. 1961)
(Gross 1961)
```

"All rendered ambiguous names, in both ambiguous and unambiguous cites, are
subject to disambiguation." The other Gross is one of 280 authors of a work that
is cited as "OpenAI et al.", so no cite shows that name.

### entry-names

```text
———. 2021. “Declaración PRISMA 2020 […]”
Page, Matthew J., Joanne E. McKenzie, Patrick M. Bossuyt, […]
```

Two works of 2021 have the same title and the same first authors. The citations
show more names to tell them apart, and "detail that distinguishes cites (such
as names, initials, and full given names) must be shown in the corresponding
bibliography entries". A line replaces the names only "when all names of the name
variable match those in the preceding bibliographic entry".

### sort-names

Two works are by "Godoy, Arilda Schmidt" and "Godoy, Arlida Schmidt"; one of them
is a mistake of its source. The style sorts by a macro that writes initials. The
key is "the string value the macro would ordinarily generate", so both are equal
and the next key decides.

### letter-order

"The assignment of year-suffixes follows the order of the bibliographies
entries." In springer-basic-author-date the entry with 26 names comes before the
one with 30.

### year-parts

```text
Judas. (2011)(c)
Judas. (2011c)
```

"By default, the year-suffix is appended the first year rendered through
`cs:date`", so it stands inside the affixes of the year. The same holds for "AD":
it "is automatically appended to positive years of less than four digits".

### ambiguous

thomson-reuters-legal-tax-and-accounting-australia has a condition with
`disambiguate="true"` for the title. Its content "is only rendered if it
disambiguates two otherwise identical citations". Two works of one author are
such citations here. citeproc-js leaves the title out, for the numbers of the
notes differ.

### initials

citeproc-js does not shorten the given name of "Gaga, Lady", and it writes "Huang
X yu" for Xiang-yu Huang. `initialize-with`: "When set, given
names are converted to initials."

### short-address

The style asks for the short form of a URL. citeproc-js makes one: it leaves out
`https://` or the last `/`. "If the "short" form is selected but unavailable, the
"long" form is rendered instead."

### term-form

harvard-pontificia-universidad-catolica-del-ecuador asks for the short form of
the term "from". Spanish has only the long one, "de", and English has "fr.".
"Locale fallback takes precedence over fallback of term forms."
