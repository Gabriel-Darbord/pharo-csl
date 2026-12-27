# Tests

```smalltalk
Metacello new
	baseline: 'CSL';
	repository: 'github://Gabriel-Darbord/pharo-csl:main/src';
	load: 'all'
```

| Package | What it tests | Needs |
| --- | --- | --- |
| `CSL-Tests` | the library | nothing |
| `CSL-Citezen-Tests` | BibTeX | nothing |
| `CSL-Conformance` | the official suite, all styles, planted faults, the examples of these pages | the files of the CSL project |
| `CSL-Conformance`, `CSLComparisonTest` | the [comparison with citeproc-js](../comparison/README.md) | the same files, and the texts of citeproc-js |

## The files of the CSL project

The official tests, the styles and the languages belong to the CSL project. They
are not in this repository. The styles and the languages are under
[CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The repository of
the tests names no licence. This fetches the three repositories, each at the
commit that the checks are made for:

```bash
scripts/fetch-data.sh /tmp/csl-data
```

| Repository | Commit |
| --- | --- |
| [test-suite](https://github.com/citation-style-language/test-suite) | `6eefc5b07c6969ab8999e48542acbcc131cba864` |
| [styles](https://github.com/citation-style-language/styles) | `e49c8ee83e9a3ca08936010dcba24f6dc3987c20` |
| [locales](https://github.com/citation-style-language/locales) | `3d449eb4123edceeb380795f1e6137e6026801da` |

The environment variable `CSL_DATA` tells the image where the files are. Set it
before the image starts, or in the image:

```text
OSEnvironment current at: 'CSL_DATA' put: '/tmp/csl-data'
```

Without this variable, the tests that need the files are skipped.

## The official suite

It has 845 tests: 646 write citations, and 199 write a bibliography. Each one has
a style, references and the expected text. `CSLSuiteTest` runs them all and
changes no expected text.

`CSLSuite` has two lists, with a reason for each test:

- `CSLSuite exclusions`: the tests that need something outside of CSL 1.0.2.
- `CSLSuite failures`: the tests whose expected text this library does not write.

All others pass. `CSLSuiteTest` fails when a test fails that is not in a list. It
also fails when a test of a list passes, so the lists stay true.

The failures have these causes:

- The expected text does not follow a sentence of the specification. The list has
  the sentence. Examples are the delimiter between the cites of one author, and
  the title case of a word in capitals.
- The texts are the same, and the test also marks a citation as changed whose
  text is the same as before.
- Only spaces at the edge of a block differ.
- The specification says nothing about the case.

To look at one of them:

```text
| suite |
suite := CSLData fromEnvironment suite.
suite resultOf: (suite cases detect: [ :each | each name = 'number_OrdinalSpacing' ])
```

## All styles

`CSLStylesTest` reads every independent style of the styles repository, and
writes one book and one article with it. None may give an error or an empty
text. Two styles have no entry for one of the two works, and the test names them.
A second test does the same with books whose dates are only a text, such as "in
press".

## Planted faults

A check is only good if it finds a mistake. `CSLPlantedFault` puts one into a
method of the library for a moment:

- the letters after the years in the wrong order;
- a doubled full stop;
- "et al." one name too early.

`CSLPlantedFaultTest` checks that the official suite finds each one.
`CSLComparisonTest` does the same for the comparison with citeproc-js.

## The examples

`CSLExamplesTest` runs the examples of the README and of the pages in `docs/`. A
line that ends with a comment is checked against the result.

## In CI

`ci.yml` runs everything on Pharo 13 and 14, and `optional.yml` on Pharo 15, the
development version. The comparison with citeproc-js runs on Pharo 14.
