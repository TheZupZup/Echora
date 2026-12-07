# Builds the Mastodon status for a GitHub Release payload (the `release`
# object from the webhook or `gh api .../releases/tags/<tag>`).
#
#   jq -r -f scripts/mastodon_release_status.jq release.json
#
# Mastodon's default limit is 500 characters. URLs count as 23 there, but the
# full URL length is budgeted here so the status fits on any instance setting.

def limit: 500;
def tags: "#Linthra #OpenSource #Music";

def strip_markdown:
  gsub("<!--.*?-->"; ""; "s")
  | gsub("!\\[[^\\]]*\\]\\([^)]*\\)"; "")
  | gsub("\\[(?<t>[^\\]]*)\\]\\([^)]*\\)"; "\(.t)")
  | gsub("<[^>]+>"; "")
  | gsub("(\\*\\*|__|`)"; "");

# Paragraphs of the notes, without headings, cleaned of Markdown.
def paragraphs:
  gsub("\r"; "")
  | strip_markdown
  | split("\n\n")
  | map(split("\n") | map(select(test("^\\s*#") | not)) | join("\n"))
  | map(gsub("^\\s+|\\s+$"; ""))
  | map(select(length > 0));

# The first prose paragraph reads best as a summary. Notes that are only
# bullets fall back to the first bullet list.
def excerpt:
  (paragraphs) as $p
  | ([$p[] | select(test("^[-*+] ") | not)] | first)
    // ($p | first)
    // ""
  | gsub("(?m)^[-*+]\\s+"; "• ")
  | gsub("[ \t]+"; " ");

def cut($max):
  if length <= $max then .
  elif $max < 2 then ""
  else .[0:$max - 1]
    | (if test("\\s") then sub("\\s+\\S*$"; "") else . end)
    | sub("[\\s,;:.]+$"; "")
    | . + "…"
  end;

(.name // "" | gsub("^\\s+|\\s+$"; "")) as $name
| (if $name == "" then .tag_name else $name end) as $title
| (if ($title | ascii_downcase | contains("linthra")) then $title
   else "Linthra \($title)" end) as $title
| "\($title) is out!" as $head
| .html_url as $url
| (limit - ($head | length) - ($url | length) - (tags | length) - 6) as $room
| (.body // "" | excerpt | cut($room)) as $text
| [$head, $text, $url, tags]
| map(select(length > 0))
| join("\n\n")
