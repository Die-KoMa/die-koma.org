# The Nix wrapper supplies the build as the first argument.
build=$(realpath "${1:?expected built site}")
published=$(realpath "${2:?expected published site}")
export LC_ALL=C

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

links() {
  local root=$1
  # Resolve relative URLs in their source page, then put both sets of
  # file URLs under the build root so local additions are checked there.
  test -f "$root/index.html" || { echo "Missing $root/index.html" >&2; return 1; }
  lychee --dump --root-dir "$root" --extensions html "$root" |
    awk -v prefix="file://$root" -v target="file://$build" '
      $0 == prefix || index($0, prefix "/") == 1 { $0 = target substr($0, length(prefix) + 1) }
      { print }
    ' | sort -u
}

links "$published" > "$tmp/published"
links "$build" > "$tmp/build"
comm -13 "$tmp/published" "$tmp/build" > "$tmp/added"

if [[ ! -s "$tmp/added" ]]; then
  echo "No added links."
  exit 0
fi

lychee --accept '200..=299,401' --include-fragments --index-files index.html \
  --fallback-extensions html --exclude-all-private - < "$tmp/added"
