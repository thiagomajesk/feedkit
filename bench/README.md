# Benchmarks

Run `bench/run.sh matrix > results.tsv` to reproduce the README table.
Each format uses 1K, 10K, 100K and 1M entries or outlines. The generator
adjusts text length to keep each entry at 256 bytes plus a fixed feed header.
The largest parse used about 9 GiB of RAM. The runner raises input and node
limits for these synthetic feeds.

Run `bench/run.sh` for the full suite, `bench/run.sh rss2` for one format,
or `bench/run.sh real` for the archived feeds. Temporary inputs are deleted
on exit.

## Generate and keep a feed

1. Build the benchmark binary in a temporary directory.

   ```sh
   dir=$(mktemp -d)
   blood build feedkit.bench.main --release -o "$dir/bench"
   ```

2. Generate a 1,000-entry RSS feed and print its location.

   ```sh
   "$dir/bench" rss2 rss2 1000 generate "$dir/feed.xml"
   echo "$dir/feed.xml"
   ```

3. Parse the same file with all extensions, with only the base format, and in 4 KiB chunks.

   ```sh
   "$dir/bench" rss2 rss2 1000 all "$dir/feed.xml"
   "$dir/bench" rss2 rss2 1000 base "$dir/feed.xml"
   "$dir/bench" rss2 rss2 1000 chunk4096 "$dir/feed.xml"
   ```

The arguments are label, format, entry count, operation and file path.
For other formats, replace both occurrences of `rss2` with `atom1`, `rss1`,
`json` or `opml`. Chunked parsing applies only to XML.

Use `prepare` instead of `generate` to write the feed once without timing it.

The binary prints the label, count, operation, bytes, median nanoseconds
and peak KiB. The script converts timings to milliseconds and adds throughput.
Use the `all` rows for full parse times. Each median covers five runs after
one warmup and excludes file I/O.
