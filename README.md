# Feedkit

Read and write RSS, RDF, Atom, JSON Feed and OPML in Blood 0.0.21.

## Examples

Read a feed with the iTunes namespace. Use `.All` for every extension.

```blood
let feed = feedkit.read(xml, .Only([.ITunes]))?
for entry in feed.entries {
    let title = entry.text("title")
    let duration = entry.text("itunes_duration")
}
```

Map a custom `<r:score>` element to `entry.text("rating")`.

```blood
@derive(feedkit.Mapping)
struct Rating {
    @feedkit.Mapping(path: "score")
    pub rating: Option<str>
}

let reader = feedkit.Reader.standard()
reader.rules.namespace("urn:ratings") { ns =>
    ns.entry() { fields => Rating.map(mut fields) }
}
let feed = reader.parse(xml)?
```

Register a new XML format with two `@derive(feedkit.Mapping)` structs.

```blood
let rules = feedkit.core.Rules.new()
rules.mapped_format<Bulletin, Notice>("news", feedkit.core.Layout {
    uri: "urn:news", feed: "bulletin", entry: "notice",
})
let feed = feedkit.Reader.with_rules(move rules).parse(xml)?
```

## Namespaces

| Namespace | Selector | Specification or reference |
| --- | --- | --- |
| Acast | .Acast | — |
| Administrative | .Admin | — |
| arXiv | .Arxiv | [arXiv API manual](https://info.arxiv.org/help/api/user-manual.html) |
| Atom 1.0 | Always enabled | [RFC 4287](https://www.rfc-editor.org/rfc/rfc4287) |
| Atom Publishing Protocol | .App | [RFC 5023](https://www.rfc-editor.org/rfc/rfc5023) |
| Atom Threading | .Thr | [RFC 4685](https://www.rfc-editor.org/rfc/rfc4685) |
| blogChannel | .BlogChannel | — |
| ccREL | .Cc | [ccREL](https://creativecommons.org/ns) |
| Content | .Content | [Content module](https://web.resource.org/rss/1.0/modules/content/) |
| Creative Commons | .CreativeCommons | [Creative Commons RSS module](https://cyber.harvard.edu/rss/creativeCommonsRssModule.html) |
| Dublin Core Terms | .DcTerms | [DCMI terms](https://www.dublincore.org/specifications/dublin-core/dcmi-terms/) |
| Dublin Core | .Dc | [DCMI elements](https://www.dublincore.org/specifications/dublin-core/dces/) |
| FeedBurner | .FeedBurner | — |
| FeedPress | .FeedPress | — |
| GeoRSS Simple | .GeoRss | [OGC GeoRSS](https://www.ogc.org/standards/georss/) |
| Google Play | .GooglePlay | [Play Podcasts schema](https://www.google.com/schemas/play-podcasts/1.0/) |
| iTunes | .ITunes | [Apple Podcasts RSS requirements](https://podcasters.apple.com/support/823-podcast-requirements) |
| Media RSS | .Media | [Media RSS](https://www.rssboard.org/media-rss) |
| OpenSearch | .OpenSearch | [OpenSearch 1.1](https://github.com/dewitt/opensearch/blob/master/opensearch-1-1-draft-6.md) |
| Pingback | .Pingback | — |
| Podcast Index | .Podcast | [Podcasting 2.0](https://github.com/Podcastindex-org/podcast-namespace/blob/main/docs/1.0.md) |
| Podlove Simple Chapters | .Psc | [Simple Chapters](https://podlove.org/simple-chapters/) |
| PRISM | .Prism | [PRISM Basic Metadata](https://www.w3.org/submissions/prism/prism-basic.html) |
| RawVoice | .RawVoice | [RawVoice RSS](https://blubrry.com/developer/rawvoice-rss/) |
| RDF | .Rdf | [RDF/XML](https://www.w3.org/TR/rdf-syntax-grammar/) |
| Slash | .Slash | [Slash module](https://web.resource.org/rss/1.0/modules/slash/) |
| Source | .Source | [Source namespace](https://source.scripting.com/) |
| Spotify | .Spotify | [Spotify Open Access](https://developer.spotify.com/business/documentation/open-access/tutorials/content) |
| Syndication | .Syndication | [Syndication module](https://web.resource.org/rss/1.0/modules/syndication/) |
| Trackback | .Trackback | [TrackBack specification](https://movabletype.org/documentation/trackback/specification.html) |
| W3C Basic Geo | .Geo | [WGS84 vocabulary](https://www.w3.org/2003/01/geo/) |
| Well-Formed Web | .Wfw | [Comment API](https://www.rssboard.org/comment-api) |
| WordPress Feed Additions | .WordPress | [Jetpack discussion](https://github.com/Automattic/jetpack/issues/35589) |
| XML | .Xml | [XML attributes](https://www.w3.org/XML/1998/namespace) |
| YouTube | .YouTube | [YouTube push notifications](https://developers.google.com/youtube/data/guides/push_notifications) |

## Parsing benchmarks

Median of five full parses with all extensions enabled and file I/O excluded. The benchmark raises input limits for large feeds. Counts refer to entries or OPML outlines.

| Format | Small (1K) | Medium (10K) | Large (100K) | Stress (1M) |
| --- | ---: | ---: | ---: | ---: |
| RSS 2.0 | 3.43 ms<br><sub>(256 KB)</sub> | 35.70 ms<br><sub>(2.56 MB)</sub> | 364.77 ms<br><sub>(25.6 MB)</sub> | 4.63 s<br><sub>(256 MB)</sub> |
| Atom 1.0 | 4.76 ms<br><sub>(256 KB)</sub> | 48.37 ms<br><sub>(2.56 MB)</sub> | 526.88 ms<br><sub>(25.6 MB)</sub> | 5.82 s<br><sub>(256 MB)</sub> |
| RSS 1.0 (RDF) | 4.70 ms<br><sub>(256 KB)</sub> | 51.13 ms<br><sub>(2.56 MB)</sub> | 499.51 ms<br><sub>(25.6 MB)</sub> | 5.31 s<br><sub>(256 MB)</sub> |
| JSON Feed 1.1 | 707 µs<br><sub>(256 KB)</sub> | 8.18 ms<br><sub>(2.56 MB)</sub> | 104.00 ms<br><sub>(25.6 MB)</sub> | 924.66 ms<br><sub>(256 MB)</sub> |
| OPML 2.0 | 1.48 ms<br><sub>(256 KB)</sub> | 17.50 ms<br><sub>(2.56 MB)</sub> | 180.59 ms<br><sub>(25.6 MB)</sub> | 1.77 s<br><sub>(256 MB)</sub> |
