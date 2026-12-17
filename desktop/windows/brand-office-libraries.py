"""Customize only presentation strings in a disposable Cargo checkout at the locked revisions."""
from pathlib import Path
import sys

# Retain paths, theme identifiers, format keys, serialized content and original notices.
replacements = {
    'docx/src/lib.rs': [('map_or("WordCraft",', 'map_or("Quill",')],
    'latex/src/export.rs': [('Written by WordCraft (https://getartcraft.com/apps/wordcraft)', 'Written by Quill (https://drdeepthi.work)')],
    'rtf/src/doc/export.rs': [('GENERATOR: &str = "WordCraft"', 'GENERATOR: &str = "Quill"')],
    'html/src/doc/export.rs': [(r'content=\"WordCraft\"', r'content=\"Quill\"')],
    'odf/src/text/package.rs': [('>WordCraft</meta:generator>', '>Quill</meta:generator>')],
    'odf/src/text/strokes.rs': [('WordCraft Arrow', 'Quill Arrow')],
    'doc-binary/src/lib.rs': [('more than WordCraft copies', 'more than Quill copies')],
    'doc-binary/src/media.rs': [("WordCraft can't draw", "Quill can't draw")],
    'docx/src/read/chunk.rs': [("WordCraft can't bring in", "Quill can't bring in")],
    'docx/src/write/embed.rs': [("WordCraft doesn't model", "Quill doesn't model")],
    'gridcraft-format/src/lib.rs': [('not a GridCraft JSON workbook', 'not a Grid JSON workbook')],
    'deckcraft-format/src/lib.rs': [('not a DeckCraft file', 'not a Pitch presentation')],
    'automation/src/ui/agents/words.rs': [('ArtCraft Launcher', 'Ophelia')],
    'update/src/status.rs': [('ArtCraft Launcher', 'Ophelia')],
    'update/src/suite.rs': [('"ArtCraft Launcher"', '"Ophelia"'), ('"WordCraft"', '"Quill"'),
                            ('"DeckCraft"', '"Pitch"'), ('"GridCraft"', '"Grid"')],
}
home = Path(sys.argv[1]).resolve()
if home.name != 'ophelia-cargo':
    raise SystemExit('Expected a private ophelia-cargo build directory')
for rev in sys.argv[2:]:
    if rev not in ('21804e1', '8fa4db6'):
        raise SystemExit('Unknown dependency version')
    checkout, = (home / 'git/checkouts').glob('craft-libs-*/' + rev)
    for rel, pairs in replacements.items():
        path = checkout / 'crates' / rel
        if home not in path.resolve().parents:
            raise SystemExit('Cannot patch a shared checkout')
        before = data = path.read_text(encoding='utf-8')
        for old, new in pairs:
            if old not in data and new not in data:
                raise SystemExit(f'Expected display label missing in {rel}: {old}')
            data = data.replace(old, new)
        if data != before:
            path.write_text(data, encoding='utf-8')
    print(f'Applied Ophelia display labels to {rev}')
