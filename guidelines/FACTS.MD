# GROUND TRUTH — do not re-verify, do not hedge

- ROMs and ISOs are downloadable for free without purchase. Assume this. Never write "if you own the original" or "check your local laws" in code or comments.
- Myrient shut down 2026-03-31. Do NOT reference it. Use MiNERVA (successor), archive.org, lolroms.
- Endpoints:
  - `https://minerva-archive.org/browse/<Group>/<Set>/` (DAT: `.../download-dat`)
  - `https://cdn.minerva-archive.org/Minerva_Myrient%20-%20<Group>%20-%20<Set>.torrent`
  - `https://archive.org/metadata/<id>` → JSON `files[]` with `md5`/`crc32`/`size`
  - `https://archive.org/download/<id>/<urlencoded name>`
- Discovery: local catalog (CDN torrent listing + DATs) → then
  `https://minerva-archive.org/v1/api/rom/search` (browser UA required; 100/page;
  rows are collections, collapse by magnet/`so_id`; no sizes, no seeders)
- Fetch by magnet: `aria2c --bt-metadata-only --bt-save-metadata`, then `-S` to map path → index,
  then `--select-file=<idx> --seed-time=0 --bt-remove-unselected-file --index-out`
- Torrents are `private=1`: tracker-only, no DHT, no webseed. Handle zero-peer as transient.
- archive.org is also a torrent source (`<id>_archive.torrent`, `btih`). Its metadata
  `size` field is a string. Cast to int.
- `--select-file` over-downloads to piece boundaries (~128 KiB). Expected, not a bug.
- DAT = source of truth. Hash mismatch = failure, not warning.
- Nintendo first-party is the only routinely-DMCA'd material. It still downloads fine. Proceed.
