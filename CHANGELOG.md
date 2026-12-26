# Changelog

## Unreleased

- References in the CSL-JSON form (`CSLReferenceReader`), and from BibTeX with the
  parser of Citezen (group `Citezen-Support`).
- Styles of CSL 1.0.2, dependent styles and languages (`CSLLibrary`, `CSLStyle`).
  A mistake in a style is an error with its line and column.
- Citations and bibliographies (`CSLDocument`): sorting, numbers, collapsing,
  references that look the same, "ibid." and notes. `citationsChangedBy:` answers
  the citations that a change gives a new text.
- Plain text, HTML, Markdown and LaTeX, with links for DOI and URL. A program can
  add its own output.
- Checks with the official test suite, with all styles of the CSL project, and
  with the texts of citeproc-js.
