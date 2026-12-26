# What is left out

## Parts of CSL

- **CSL-M**, the extensions of Juris-M for law and for references in several
  languages. A style that uses them is an error with its place.
- **Styles older than CSL 1.0.** The CSL project has a program that updates them.
- **Checking a style against the schema.** The reader finds the mistakes that
  change the text, see [Styles and languages](styles.md#a-mistake-in-a-style). It
  is no complete validator.

## Decisions where CSL says nothing

- Sorting follows the language of the document, with
  [Collation](https://github.com/Gabriel-Darbord/pharo-collation).
- The page layout of a bibliography is left to the program, see
  [Outputs](outputs.md#lines-of-the-bibliography).
- A reference without any text in a citation gives an empty text. Other programs
  write an error message there.

## What belongs to other programs

- Looking for references, and correcting them.
- Reading RIS, EndNote or RDF. Zotero turns them into CSL-JSON.
- Word and OpenDocument files.
- An editor for styles. The CSL project has a
  [visual editor](https://editor.citationstyles.org).

## The official test suite

Some of its tests expect something else than the specification says, or need
something outside of it. [Tests](testing.md) says where the list is.
