#!/usr/bin/env bash
#
# inline-site-map.sh — puts the engine's map code into a built trip page.
#
#   scripts/inline-site-map.sh <page>
#
# /trip site runs it after every build and every patch. It fills the page's one map slot,
# `<!--tp:map-->`, with assets/site-map/: the pinned MapLibre GL library and stylesheet, compressed,
# and site-map.js, which draws every map on the page. It writes nothing else in the page, reaches no
# network, and run twice on one page the second run writes nothing. The slot stands after every map,
# so whoever edits the page reads and changes only the lines above it.
#
# To move to another MapLibre GL version: take maplibre-gl.js, maplibre-gl.css and LICENSE.txt from
# the package's dist/ and root on registry.npmjs.org, checked against the integrity hash the registry
# publishes for it; put them in assets/site-map/ under the names SHA256SUMS lists; write their sums
# there; and look at a built page. From version 6 the library is two module files, which this does not
# pack.
#
# Exit 0  the slot is filled, was already current, or the page has no map
#      1  the page needs a repair, named on stderr; the page is unchanged
#      2  this could not run: an unreadable page, or a library file that is not the pinned one;
#         the page is unchanged
#
set -euo pipefail
ASSETS="$(cd "$(dirname "${BASH_SOURCE[0]}")/../assets/site-map" && pwd)"

page="${1:-}"
[ $# -eq 1 ] || { echo "usage: inline-site-map.sh <page>" >&2; exit 2; }
case "$page" in *-travel-site.html) ;; *) echo "inline-site-map: not a trip page (*-travel-site.html): $page" >&2; exit 2 ;; esac
{ [ -f "$page" ] && [ ! -L "$page" ] && [ -r "$page" ] && [ -w "$page" ]; } \
  || { echo "inline-site-map: the page is not a regular file this can read and write: $page" >&2; exit 2; }

cannot_write() { echo "inline-site-map: cannot write in the page's folder: $(dirname "$page")" >&2; exit 2; }
out="$(mktemp "$page.XXXXXX" 2>/dev/null)" || cannot_write
trap 'rm -f "$out"' EXIT
cp -p "$page" "$out" || cannot_write   # the page's mode, which mktemp does not take

rc=0
perl -MDigest::SHA=sha256_hex -MIO::Compress::Gzip=gzip -MMIME::Base64=encode_base64 -MJSON::PP=decode_json -e '
  use strict; use warnings;
  my ($assets, $page, $out) = @ARGV;
  sub stop { my ($rc, $why) = @_; print STDERR "inline-site-map: $why\n"; exit $rc }
  sub slurp { open(my $h, "<:raw", $_[0]) or stop(2, "cannot read $_[0]"); local $/; my $b = <$h>; return $b }
  my $html = slurp($page);
  my %file;
  for (split /\n/, slurp("$assets/SHA256SUMS")) {
    my ($sum, $name) = /\A([0-9a-f]{64})  ([\w.-]+)\z/ or stop(2, "SHA256SUMS holds a line this cannot read");
    $file{$name} = slurp("$assets/$name");
    sha256_hex($file{$name}) eq $sum or stop(2, "$name is not the pinned file; restore assets/site-map from the engine");
  }
  exists $file{$_} or stop(2, "SHA256SUMS does not name $_") for qw(maplibre-gl.js maplibre-gl.css LICENSE.maplibre-gl.txt);
  # The licence asks that its notice travel with every copy, so it goes into the page with the library.
  my $library = "/*!\n$file{q(LICENSE.maplibre-gl.txt)}\n*/\n$file{q(maplibre-gl.js)}";

  my ($open, $close) = ("<!--tp:map-->", "<!--/tp:map-->");
  my $slots = () = $html =~ /\Q$open\E/g; my $ends = () = $html =~ /\Q$close\E/g;
  (my $own = $html) =~ s/\Q$open\E.*?\Q$close\E//s;
  # A browser ends a script at </script in any case, whatever follows the name, so this does too.
  my @data = $own =~ m{<script\b[^>]*\bclass="map-data"[^>]*>(.*?)</script[\s/>]}gis;
  stop(1, "the page loads a map library or tiles of its own (Leaflet, CARTO or a CDN copy); move each map to the form in reference/site-layout-spec.md, Maps, and take the old script, stylesheet and tile address out")
    if $own =~ /cartocdn\.com|\b(?-i:L)\.(?:map|tileLayer)\(|<(?:script|link)\b[^>]*(?:leaflet|maplibre|mapbox)/i;
  stop(1, "the page holds the map library but not $close after it, so its end cannot be found; put $close back after the last script the library brought, or take those scripts out and leave $open")
    if $own =~ /\bid="tp-map-(?:css|js)"/;
  my @class = map { split } $own =~ /\bclass="([^"]*)"/g;
  my $zones = grep { $_ eq "map-zone" } @class; my $canvases = grep { $_ eq "map-canvas" } @class;
  if (!@data && !$zones && !$slots) { print "inline-site-map: the page has no map\n"; exit 3 }
  stop(1, "the page must hold $open exactly once, before <!--tp:version-->; it holds it $slots times") if $slots != 1;
  stop(1, "the page holds $close $ends times; it is written by this script, once") if $ends > 1;
  stop(1, "the page has $zones map zones and " . @data . " map-data blocks; each map holds one, in the form in reference/site-layout-spec.md, Maps") if $zones != @data;
  stop(1, "the page has $zones map zones and $canvases elements of class map-canvas; each map holds one, in the form in reference/site-layout-spec.md, Maps") if $zones != $canvases;
  stop(1, "$open must come after every map") if rindex($html, "class=\"map-data\"") > index($html, $open);
  my $n = 0;
  for (@data) {
    $n++;
    stop(1, "map $n: its map-data holds a <, which can end the data early in a browser; write it \\u003c") if /</;
    my $d = eval { decode_json($_) };
    ref $d eq "HASH" or stop(1, "map $n: its map-data is not a JSON object; a < in a name is written \\u003c");
    my @p = map { ref $_ eq "ARRAY" ? @$_ : () } @$d{qw(stops others)};
    @p or stop(1, "map $n: it has no stop to draw");
    for my $p (@p) {
      my $at = ref $p eq "HASH" ? $p->{at} : undef;
      (ref $at eq "ARRAY" && @$at == 2 && defined $p->{name} && !grep { !defined || !/\A-?[0-9]+(?:\.[0-9]+)?\z/ } @$at)
        or stop(1, "map $n: each point needs a name and \"at\": [latitude, longitude]");
      (abs $at->[0] <= 90 && abs $at->[1] <= 180) or stop(1, "map $n: a point is outside the range of latitude, longitude; the two may be swapped");
    }
  }

  sub pack_b64 { my $z; gzip(\$_[0], \$z, -Level => 9, -Minimal => 1) or stop(2, "could not compress the library"); return encode_base64($z, "") }
  my $fill = join "\n", $open,
    "<style>:where(.map-zone){position:relative;min-height:260px}.map-zone{isolation:isolate}.map-zone>.map-canvas{position:absolute;inset:0}.map-zone>.map-note{position:absolute;left:8px;top:8px;right:56px;margin:0;padding:6px 10px;background:#fff;color:#1a1a2e;font-size:13px;line-height:1.35;border-radius:4px;z-index:2}.map-zone>.map-note[hidden]{display:none}</style>",
    "<script type=\"application/octet-stream\" id=\"tp-map-css\">" . pack_b64($file{"maplibre-gl.css"}) . "</script>",
    "<script type=\"application/octet-stream\" id=\"tp-map-js\">" . pack_b64($library) . "</script>",
    "<script>\n" . slurp("$assets/site-map.js") . "</script>", $close;
  $ends ? $html =~ s/\Q$open\E.*?\Q$close\E/$fill/s : $html =~ s/\Q$open\E/$fill/;
  open(my $o, ">:raw", $out) or stop(2, "cannot write beside the page"); print $o $html; close $o or stop(2, "cannot write beside the page");
' "$ASSETS" "$page" "$out" || rc=$?
case "$rc" in 0) ;; 3) exit 0 ;; 1) exit 1 ;; *) exit 2 ;; esac

if cmp -s "$page" "$out"; then echo "inline-site-map: already current"; exit 0; fi
{ touch "$out" && mv -f "$out" "$page"; } || cannot_write
echo "inline-site-map: filled ($(wc -c < "$page" | tr -d ' ') bytes)"
