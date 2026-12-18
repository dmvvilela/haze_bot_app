"""Build Haze's offline songbook from the local film projects.

Run python3 tool/prepare_songs.py PATH_TO_PRODUCTIONS with soundfile, node and
cwebp installed. Each film's src folder needs its built movie.cjs and npm ci.
The original renders and proof folders are never modified.
"""
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import soundfile as sf

OUT = Path(__file__).resolve().parents[1] / 'assets' / 'songs'


def recording(key, wav, cues):
    info = sf.info(wav)
    lines = json.loads(cues.read_text())
    previous = 0
    for start, end, sentence, offsets in lines:
        assert previous <= start < end <= info.duration
        assert len(sentence.split()) == len(offsets)
        assert offsets == sorted(set(offsets)) and offsets[0] == 0
        assert start + offsets[-1] < end
        previous = end
    with sf.SoundFile(wav) as src, sf.SoundFile(
        OUT / f'{key}.ogg', 'w', src.samplerate, src.channels, subtype='VORBIS'
    ) as dst:
        for block in src.blocks(blocksize=65536, dtype='float32'):
            dst.write(block)
    assert sf.info(OUT / f'{key}.ogg').frames == info.frames
    (OUT / f'{key}.json').write_text(
        '[\n  ' + ',\n  '.join(json.dumps(row, ensure_ascii=False) for row in lines) + '\n]\n'
    )
    print(key, round(info.duration * 1000), 'ms,', len(lines), 'lines')
    return len(lines)


def illustrations(key, scene, count, times):
    # A clean still per lyric line plus a final image for the instrumental outro.
    assert len(times) == count + 1
    with TemporaryDirectory() as td:
        work = Path(td)
        (work / 'proof').mkdir()
        for font in scene.glob('Nunito*.ttf'):
            (work / font.name).symlink_to(font)
        subprocess.run(
            ['node', scene / 'movie.cjs', 'proof', *map(str, times)],
            cwd=work, env=dict(os.environ, W='1120', CLEAN='1', POSTER=''), check=True
        )
        for i in range(len(times)):
            subprocess.run([
                'cwebp', '-quiet', '-q', '82', '-m', '6', work / 'proof' / f'{i}.jpg',
                '-o', OUT / f'{key}_{i:02d}.webp'
            ], check=True)


def main(root):
    OUT.mkdir(parents=True, exist_ok=True)
    rua = root / 'Se-Essa-Rua-Fosse-Minha'
    pt = root / 'christmas/Noite-Feliz-PT-BR'
    en = root / 'christmas/Silent-Night-EN'
    n = recording('rua', rua / 'Se-Essa-Rua-Fosse-Minha.wav', rua / 'Filme/src/versos.json')
    illustrations('rua', rua / 'Filme/src', n,
                  [10.4, 15.56, 22.8, 30.19, 32.7, 42.4, 47.6, 53.4, 59.36,
                   67.34, 73.92, 79.8, 86.75])
    n = recording('noite', pt / 'Orquestra/Noite-Feliz-Orquestra.wav', pt / 'Filme/src/versos.json')
    english = recording('silent', en / 'Orchestra/Silent-Night-Orchestra.wav', en / 'Film/src/lyrics.json')
    assert n == english
    illustrations('night', en / 'Film/src', n,
                  [8.2, 15.36, 24.36, 30.3, 40, 48, 55.3, 63.4, 70.4, 80.7,
                   88, 95, 103.4, 112.3, 118.57, 126.3, 136, 143.4, 152.5])


if __name__ == '__main__':
    main(Path(sys.argv[1]).resolve())
