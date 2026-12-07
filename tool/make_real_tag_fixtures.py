"""Writes the real_* fixtures in test/fixtures/tags/, which real_cases.txt
there describes.

The other fixtures are built byte by byte from the specs. These come from
real encoders and muxers instead (ffmpeg with its usual libraries), so the
readers are also held to files laid out the way a tagger or a ripper writes
them: padding, encoder tags, seek tables, a cover as an attached picture,
disc numbers in each container's own field.

Each file is a quarter of a second of silence, so it stays small. Run it
from the repository root after changing a case, then check the diff of
real_cases.txt (the Rust test prints the line it read for a file that
doesn't match):

    python3 tool/make_real_tag_fixtures.py

ffmpeg's output is not byte-for-byte stable across its versions, so the
files are committed and only rewritten on purpose.
"""

from __future__ import annotations

import struct
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent / "test" / "fixtures" / "tags"

TAGS = {
    "title": "Real",
    "artist": "Ann",
    "album_artist": "Band",
    "album": "Discs",
    "track": "2/9",
}


def run(args: list[str]) -> None:
    subprocess.run(
        ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True
    )


def silence(rate: int, seconds: str = "0.25") -> list[str]:
    # -t before -i: an input limit, so a cover stream can't keep it going.
    return ["-t", seconds, "-f", "lavfi", "-i", f"anullsrc=r={rate}:cl=stereo"]


def metadata(tags: dict[str, str]) -> list[str]:
    args: list[str] = []
    for key, value in tags.items():
        args += ["-metadata", f"{key}={value}"]
    return args


def write(
    name: str,
    codec: list[str],
    *,
    rate: int = 44100,
    disc: str | None = None,
    cover: Path | None = None,
    extra: list[str] | None = None,
    tags: dict[str, str] | None = None,
) -> None:
    fields = dict(TAGS if tags is None else tags)
    if disc is not None:
        fields["disc"] = disc
    args = silence(rate)
    if cover is not None:
        args += ["-i", str(cover), "-map", "0", "-map", "1", "-c:v", "copy"]
        args += ["-disposition:v", "attached_pic"]
    args += codec + metadata(fields) + (extra or []) + [str(HERE / name)]
    run(args)


def id3v23(frames: dict[str, str]) -> bytes:
    """A minimal ID3v2.3 tag of Latin-1 text frames."""
    body = b"".join(
        name.encode()
        + struct.pack(">I", len(value) + 1)
        + b"\0\0\0"
        + value.encode("latin-1")
        for name, value in frames.items()
    )
    size = bytes((len(body) >> shift) & 0x7F for shift in (21, 14, 7, 0))
    return b"ID3\3\0\0" + size + body


def main() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        cover = Path(tmp) / "cover.png"
        run(["-f", "lavfi", "-i", "color=c=red:s=4x4", "-frames:v", "1", str(cover)])

        write("real_flac.flac", ["-c:a", "flac"], disc="2/3", cover=cover)
        write("real_flac_disc_word.flac", ["-c:a", "flac"], disc="Disc 1")
        write("real_flac_disc_zero.flac", ["-c:a", "flac"], disc="0")
        write("real_vorbis.ogg", ["-c:a", "libvorbis"], disc="1")
        write("real_opus.opus", ["-c:a", "libopus"], rate=48000, disc="02")
        write(
            "real_mp3_v24.mp3",
            ["-c:a", "libmp3lame", "-b:a", "32k", "-id3v2_version", "4"],
            disc="2/3",
            cover=cover,
        )
        write(
            "real_mp3_v23.mp3",
            ["-c:a", "libmp3lame", "-b:a", "32k", "-id3v2_version", "3"],
            disc="3",
            extra=["-write_id3v1", "1"],
        )
        write(
            "real_mp3_no_tags.mp3",
            ["-c:a", "libmp3lame", "-b:a", "32k", "-write_xing", "0"],
            tags={},
            extra=["-id3v2_version", "0", "-map_metadata", "-1"],
        )
        write("real_aac.m4a", ["-c:a", "aac", "-b:a", "32k"], disc="2/3", cover=cover)
        write("real_alac.m4a", ["-c:a", "alac"], disc="1/1")
        write("real_wav.wav", ["-c:a", "pcm_s16le"], rate=8000, disc="2")
        write(
            "real_aiff.aiff",
            ["-c:a", "pcm_s16be"],
            rate=8000,
            disc="4",
            extra=["-write_id3v2", "1"],
        )
        write("real_wavpack.wv", ["-c:a", "wavpack"], rate=8000, disc="2/2")
        # WebM saved under the name of what it carries, as downloaders do.
        write(
            "real_webm.opus",
            ["-c:a", "libopus", "-f", "webm"],
            rate=48000,
            disc="1/2",
        )
        # Raw ADTS AAC, with and without the ID3v2 tag ffmpeg can put first.
        write("real_adts.aac", ["-c:a", "aac", "-b:a", "32k"], tags={})
        write(
            "real_adts_id3.aac",
            ["-c:a", "aac", "-b:a", "32k"],
            disc="1",
            extra=["-write_id3v2", "1"],
        )
        # An ID3v2 tag some taggers put in front of a FLAC: the FLAC's own
        # fields win, the tag fills in the disc the FLAC lacks.
        flac = (HERE / "real_flac_disc_word.flac").read_bytes()
        (HERE / "real_id3_then_flac.flac").write_bytes(
            id3v23({"TIT2": "Not this", "TPOS": "5/6"}) + flac
        )
        write(
            "real_mka.mka",
            ["-c:a", "flac"],
            disc="3",
            extra=[
                "-attach",
                str(cover),
                "-metadata:s:t",
                "mimetype=image/png",
                "-metadata:s:t",
                "filename=cover.png",
            ],
        )


if __name__ == "__main__":
    main()
