# lk21-cli tests: offline parsers for search, detail, episodes, and players.

_fixtures="fixtures"

# SEARCH

_movies="$(cat "$_fixtures/search_movies.json" | parse_search_json)"
assert_eq "24" "$(printf '%s\n' "$_movies" | wc -l | tr -d '[:space:]')" \
    "parse_search_json keeps every result, including the last"
assert_eq "movie" "$(printf '%s\n' "$_movies" | head -n 1 | cut -f1)" \
    "parse_search_json reads the content type"
assert_eq "batman-knightfall-part-1-knightfall-2026" \
    "$(printf '%s\n' "$_movies" | head -n 1 | cut -f2)" \
    "parse_search_json reads the slug"
assert_eq "Batman: Knightfall - Part 1: Knightfall (2026)" \
    "$(printf '%s\n' "$_movies" | head -n 1 | cut -f3)" \
    "parse_search_json keeps the full title"
assert_eq "2026" "$(printf '%s\n' "$_movies" | head -n 1 | cut -f4)" \
    "parse_search_json reads the year"
assert_eq "8.2" "$(printf '%s\n' "$_movies" | head -n 1 | cut -f5)" \
    "parse_search_json reads the rating"
assert_eq "Batman: Knightfall - Part 1: Knightfall (2026) [8.2]" \
    "$(printf '%s\n' "$_movies" | head -n 1 | cut -f8)" \
    "parse_search_json does not duplicate the year in the menu"

_series="$(cat "$_fixtures/search_series.json" | parse_search_json)"
assert_eq "series" "$(printf '%s' "$_series" | cut -f1)" \
    "parse_search_json recognises a series"
assert_eq "queen-of-tears-2024" "$(printf '%s' "$_series" | cut -f2)" \
    "parse_search_json reads a series slug"
assert_eq "1" "$(printf '%s' "$_series" | cut -f6)" \
    "parse_search_json reads season numbers"
assert_eq "16" "$(printf '%s' "$_series" | cut -f7)" \
    "parse_search_json reads episode counts"
assert_contains "[S1 E16]" "$(printf '%s' "$_series" | cut -f8)" \
    "parse_search_json marks series with season and episode"

# DETAIL

_detail="$(cat "$_fixtures/movie_detail.html")"
assert_eq "Avengers: Endgame (2019)" "$(printf '%s' "$_detail" | parse_detail_title)" \
    "parse_detail_title reads the h1"
assert_eq "2019" "$(printf '%s' "$_detail" | parse_detail_year)" \
    "parse_detail_year reads the year from the title"
assert_eq "8.2" "$(printf '%s' "$_detail" | parse_detail_rating)" \
    "parse_detail_rating reads the base rating"
assert_eq "Action, Adventure, Sci-fi" "$(printf '%s' "$_detail" | parse_detail_genres)" \
    "parse_detail_genres reads only the tag list"
assert_eq "United States" "$(printf '%s' "$_detail" | parse_detail_country)" \
    "parse_detail_country reads only the tag list"
assert_eq "HD" "$(printf '%s' "$_detail" | parse_detail_quality)" \
    "parse_detail_quality reads the label"
assert_contains "Kekalahan pahit melawan Thanos" \
    "$(printf '%s' "$_detail" | parse_detail_synopsis)" \
    "parse_detail_synopsis keeps the synopsis text"
assert_eq "0" "$(printf '%s' "$_detail" | grep -c 'Mengalihkan ke nontondrama')" \
    "movie detail is not a redirect page"

# EPISODES

_series_detail="$(cat "$_fixtures/series_detail.html")"
_eps="$(printf '%s' "$_series_detail" | parse_season_data | parse_episode_json)"
assert_eq "16" "$(printf '%s\n' "$_eps" | wc -l | tr -d '[:space:]')" \
    "parse_episode_json finds every episode"
assert_eq "1	1	queen-of-tears-season-1-episode-1-2024" \
    "$(printf '%s\n' "$_eps" | head -n 1 | cut -f1-3)" \
    "parse_episode_json maps season, episode, and slug"
assert_eq "Queen of Tears - Season 1 Episode 16 (2024)" \
    "$(printf '%s\n' "$_eps" | tail -n 1 | cut -f4)" \
    "parse_episode_json keeps episode titles"

# PLAYERS

assert_eq "https://videonode.de/iframe3/p2p/2mUBBmhmPEAKpgUEf8yPYg?v=1" \
    "$(printf '%s' "$_detail" | parse_player_iframe)" \
    "parse_player_iframe reads the main player"
assert_eq "https://videonode.de/iframe3/p2p/N0j28tdsx9H6viuXvBWDMg?v=1" \
    "$(printf '%s' "$(cat "$_fixtures/episode_detail.html")" | parse_player_iframe)" \
    "parse_player_iframe reads an episode player"
assert_eq "https://videonode.de/iframe3/cast/2rlvShgwrGEbqB7yEyDIbA" \
    "$(printf '%s' "$_detail" | parse_player_iframe cast)" \
    "parse_player_iframe selects the requested server"
assert_eq "p2p" "$(printf 'https://videonode.de/iframe3/p2p/abc?v=1' | parse_player_host)" \
    "parse_player_host reads the host"
assert_eq "abc" "$(printf 'https://videonode.de/iframe3/p2p/abc?v=1' | parse_player_id)" \
    "parse_player_id drops the query string"
assert_eq "https://playcdn.de/MjFmZjBjY2E2ZWFkM2YyMaR7QSxnc7w?cb=3" \
    "$(cat "$_fixtures/videonode_api.json" | parse_embed_url)" \
    "parse_embed_url decodes escaped slashes"
assert_eq "https://stream.playcdn.de/playlist/462b47af1eff1f1f2073692943e44359/2/480.m3u8?x=1" \
    "$(cat "$_fixtures/verify.json" | parse_file_url)" \
    "parse_file_url decodes the m3u8 URL"

# BROWSE

_list="$(cat "$_fixtures/list_rating.html" | parse_list_html)"
assert_eq "fragments-belonging-2026" "$(printf '%s\n' "$_list" | head -n 1 | cut -f2)" \
    "parse_list_html skips the page header"
assert_eq "Fragments of Belonging (2026) [HD] [59.9]" \
    "$(printf '%s\n' "$_list" | head -n 1 | cut -f8)" \
    "parse_list_html formats a list row"

# HELPERS

assert_eq "https://tv1.nontondrama.vip" \
    "$(url_origin 'https://tv1.nontondrama.vip/queen-of-tears-2024')" \
    "url_origin keeps only the origin"
assert_eq "Queen's Game & More" \
    "$(printf '{"title":"Queen\\u0027s Game \\u0026 More"}' | json_str_field title)" \
    "json_str_field decodes JSON escapes"
assert_eq "$(printf '\033[1mSelect\033[0m title: ')" \
    "$( ( menu_program=fzf; menu_label "Select" "title: " ) )" \
    "menu_label bolds only for fzf"
assert_eq "Select title: " \
    "$( ( menu_program=plain; menu_label "Select" "title: " ) )" \
    "menu_label stays plain for the fallback menu"

# HISTORY

_old_hist="$histfile"
histfile="$PWD/fixtures/history.tmp"
: >"$histfile"
history_set series queen-of-tears-2024 "Queen of Tears (2024)" 1 3
history_set movie avengers-endgame-2019 "Avengers: Endgame (2019)" "" ""
assert_eq "2" "$(history_list | wc -l | tr -d '[:space:]')" \
    "history_list returns every entry"
assert_eq "series	queen-of-tears-2024	Queen of Tears (2024)	1	3" \
    "$(history_list | head -n 1 | cut -f1-5)" \
    "history_set keeps the series position"
assert_eq "Queen of Tears (2024) S1E3" \
    "$(history_list | head -n 1 | cut -f6)" \
    "history_list formats the continue label"
history_set series queen-of-tears-2024 "Queen of Tears (2024)" 1 4
assert_eq "2" "$(history_list | wc -l | tr -d '[:space:]')" \
    "history_set updates instead of duplicating"
assert_eq "4" "$(history_list | head -n 1 | cut -f5)" \
    "history_set stores the newest episode"
rm -f "$histfile"
histfile="$_old_hist"
