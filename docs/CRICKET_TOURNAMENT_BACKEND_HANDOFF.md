# SPOTO User App · Cricket tournament API handoff

16 December 2026 · Flutter `dev` at `1d0d322` · [Figma User App](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=0-1)

**Please map each open item below to a User API and share a sanitized response.** If a field already exists, its JSON path and a Postman example are enough. If coverage is partial, identify the missing fields and planned changes. The priority is to replace sample fixtures, results, standings and awards with authoritative data.

## Decisions requested from backend

| Ref | What needs confirmation | Screen sections |
|---|---|---|
| A | Tournament summary, featured selection, registered team count versus capacity, fee, kickoff and broadcaster | 1–3, 13 |
| B | Last ten head-to-head meetings, team pair and competition scope | 3 |
| C | Tournament match status codes, team filter, pagination, score availability and result fields | 2, 4, 14 |
| D | Complete participant list, tournament-specific squad, roles and support staff visible to a spectator | 5–6 |
| E | Official standings, qualification, tie-breaks, group order and recent form | 7 |
| F | Tournament totals, leaderboard category codes, fantasy points and team filtering | 8–9 |
| G | Public player profile, ball-type career splits and history across tournaments | 10 |
| H | Prize type, amount, currency and ordering for team and player awards | 11 |
| I | All venues and tournament match counts at each venue | 12 |

These nine questions may be answered by shared resources. **Captain OTP already has a documented contract** in the 9 December User Frontend Integration Guide, §11. Section 15 records the remaining app work.

## How to read this request

- **Connected** means the Flutter flow calls the route. **Reuse** means a client method exists elsewhere. **Confirm** means the required response or access scope could not be established from Flutter and the guide. No live API responses were captured.
- Routes below use `/api/v1/user` and the authenticated User bearer token. GET parameters go in the query. Use JSON for POST. Examples use fictional IDs. Except for the documented OTP contract, example keys and values describe the requested information. Existing equivalent field names are welcome.
- Use tournament `42`, match `501`, teams `11` and `12`, player `81` and venue `7` as linked examples. Please identify the canonical player ID if a User, roster entry and player have different IDs.
- Return timestamps with an offset and the tournament timezone. Keep date-only fields as dates. Document nullability and distinguish zero, unavailable, yet to play and no result. Money needs a decimal amount and currency.
- For each paginated read, confirm defaults, maximum page size, sort order and the location of rows and metadata. The app needs filters applied before pagination. An example empty success follows.

```json
{"success":true,"message":"No matches","data":{"data":[],"current_page":1,"last_page":1,"per_page":30,"total":0,"next_page_url":null}}
```

## Screen-by-screen requests

### 1. Tournaments → Cricket

**Connected** · `GET /sports`, `GET /tournaments`, `GET /matches/live`, `GET /matches/upcoming`, `GET /matches`.

**Request** · Sport ID from the catalog, optional `search`, `page`, `per_page` on supported lists. Confirm how the history feed limits results to past matches.

**Response** · Sports need `id, name`. Tournament cards need `id, name, logo_url, sport, status, city, start_date, end_date, format`. Match rows need their own ID and tournament reference per §2. Confirm how standalone matches are marked. Flutter must avoid opening a tournament for a null tournament ID.

### 2. Live cricket card

**Connected** · `GET /matches/live?sport_id={sportId}&page=1&per_page=20`. The card opens tournament details by tournament ID. The live action opens score by match ID.

**Response** · Please map the following match row for both feed and fixture list. Include team ownership of each innings, round, start time, venue, recent deliveries and the latest score update. Confirm the format for extras, wickets, multiple innings and super overs.

```json
{
  "id":501,"tournament_id":42,"tournament":{"id":42,"name":"City Cup","logo_url":null},
  "sport":{"id":1,"name":"Cricket"},"sport_format":{"name":"T20"},"round":{"name":"Group A"},
  "match_number":8,"status_key":"LIVE","status_label":"Live",
  "schedule":{"start_at":"2026-12-16T15:00:00+05:30"},"timezone":"Asia/Kolkata",
  "venue":{"id":7,"name":"Central Ground","city":"Hyderabad"},
  "team_a":{"id":11,"name":"Falcons","logo_url":null},"team_b":{"id":12,"name":"Stars","logo_url":null},
  "innings":[{"team_id":11,"runs":92,"wickets":3,"legal_balls":53,"overs":"8.5"}],
  "batting_team_id":11,"recent_balls":["1","Wd","4","W","0","2"],
  "status_note":"Falcons batting","result":null,"updated_at":"2026-12-16T15:38:00+05:30"
}
```

Overs use cricket notation. Please identify how a missing score differs from a side that has yet to bat.

### 3. [Overview](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4517-8692)

**Reuse** · `GET /tournaments/42`. The new overview currently uses the incoming match and sample values. The app needs the tournament record even when the feed carries only a summary.

**Response** · Example detail data, with the tournament summary shared by Info and Venues.

```json
{
  "tournament":{"id":42,"name":"City Cup","logo_url":null,"city":"Hyderabad","host":"India",
    "start_date":"2026-12-14","end_date":"2026-12-20","timezone":"Asia/Kolkata",
    "kickoff_at":"2026-12-14T09:00:00+05:30","format":"T20","registered_teams":12,
    "max_teams":16,"registration_fee":"999.00","currency":"INR","broadcaster":null},
  "featured_match_ids":[501,502,503],"squad_preview_team_ids":[11,12]
}
```

- **Featured Matches** · Return up to three ordered match summaries from this tournament or document the selection rule for §4. Today Flutter can mix unrelated live matches.
- **Head to Head** · Confirm the read for `team_a_id=11&team_b_id=12&limit=10`. Specify whether history covers this tournament or all cricket meetings and how the pair is chosen on direct entry. Example data follows.
- **Team Squad** · Use the participant IDs from §5. Confirm which teams appear first. **Teams / Entry Fee / Kickoff** need the intended count, actual fee and first scheduled date.

```json
{"team_a_id":11,"team_b_id":12,"meetings":8,"team_a_wins":4,"team_b_wins":3,"ties":0,"no_results":1}
```

### 4. [Matches](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4517-13870) · All, Live, Upcoming, Past

**Connected** · `GET /matches?tournament_id=42&page=1&per_page=30`. Current Flutter reads only the first page and may retain generated fixtures after empty or failed responses.

**Request** · Confirm supported integer `status` values and whether `team_id` is supported. All should omit the status filter. Please map scheduled, live, completed, postponed, abandoned, cancelled, tied and no-result states to the tabs.

**Response** · Paginated §2 rows. Upcoming needs scheduled date/time and unresolved team labels. Live needs current innings, target, runs and balls required when applicable. Past needs both final scores and the official outcome. Example completed result below.

```json
{"status_key":"COMPLETED","result":{"winner_team_id":12,"summary":"Stars won by 4 wickets","margin_text":"by 4 wickets","method":null}}
```

Please include one no-result example with no winner. Flutter will route each row by status, remove fabricated winners and load later pages.

### 5. Teams

**Confirm** · Please identify the participants array in tournament detail or the User read for `tournament_id=42` with pagination if needed. The two sides in a match cannot supply the full field. Flutter currently adds four sample teams and fixed player counts.

**Response** · One row per participating team, with stable team ID, registration ID if distinct, name, short name, logo, registered squad count and group. Clarify whether withdrawn or pending entries appear.

```json
{"tournament_id":42,"teams":[{"team_id":11,"registration_id":901,"name":"Falcons","short_name":"FAL","logo_url":null,"players_count":15,"group_id":3}]}
```

### 6. [Team Squad](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4537-7130)

**Reuse candidates** · `GET /tournaments/42/registration-roster/11`, `GET /teams/11`, `GET /teams/11/players`. Confirm which read returns the registered tournament squad to an ordinary viewer. A team’s current membership may differ from the registered squad.

**Request** · Tournament ID and team ID. If paginated, confirm role filtering and counts for All, Batters, Bowlers, All-rounders and Wicketkeepers. Otherwise Flutter can filter the complete list.

**Response** · Include public player identity, role codes, captain and keeper indicators, avatar, staff designation and stable ordering. Identify the ID used by player statistics.

```json
{"tournament_id":42,"team_id":11,"players":[{"player_id":81,"display_name":"A. Rao","photo_url":null,"role":"BATTER","is_captain":true,"is_wicketkeeper":false}],"support_staff":[{"display_name":"S. Roy","designation":"Coach","photo_url":null}]}
```

### 7. [Points Table](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4548-9455) and [Team Form](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4641-12802)

**Confirm** · Identify the standings resource. Flutter currently assigns points, NRR and form by row position.

**Request** · Tournament ID, optional stage/group ID where applicable. Confirm whether one read includes form and the number and direction of displayed fixtures.

**Response** · Official rank and group order, team identity, played, won, lost, tied, no result, points, signed net run rate, qualification status and ordered form. Specify how penalties, ties, abandoned games and unplayed fixtures affect the table. Return null for an unavailable NRR.

```json
{"tournament_id":42,"groups":[{"id":3,"name":"Group A","rows":[{"rank":1,"team_id":11,"name":"Falcons","logo_url":null,"played":4,"won":3,"lost":1,"tied":0,"no_result":0,"nrr":"+0.577","points":6,"qualification_status":"QUALIFIED","form":[{"match_id":498,"outcome":"W"},{"match_id":499,"outcome":"L"},{"match_id":502,"outcome":"YET_TO_PLAY"}]}]}]}
```

### 8. Stats summary

**Reuse** · `GET /statistics/leaderboard-categories` and `GET /tournaments/42/leaderboards/{category}?limit=1`. The existing statistics flow reads categories and entries. The new tab uses fixed leaders and tournament totals.

**Request** · Please provide supported cricket category codes, grouping, display order and the source of tournament-wide fours and sixes. If available, share a combined leaders response to avoid one call per card.

**Response** · Category code, label, group, sort order, metric/unit, leader identity, photo, team and value. Confirm the source for fantasy points and whether super overs count. A leader’s individual boundary count cannot supply the tournament total.

```json
{"totals":{"sixes":45,"fours":129},"categories":[{"code":"MOST_RUNS","group":"BATTING","label":"Most Runs","order":1}],"leaders":[{"category":"MOST_RUNS","player_id":81,"team_id":11,"display_name":"A. Rao","team_name":"Falcons","photo_url":null,"value":144}]}
```

### 9. [All Stats](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4634-10285) · Podium and ranked list

**Reuse** · `GET /tournaments/42/leaderboards/{category}?page=1&per_page=25&include_super_overs=0`. The client also supports `limit` for previews. Please confirm optional team filtering before ranking and pagination, and whether a filtered board retains global ranks.

| Group | Metrics requiring a category mapping |
|---|---|
| Batting | Most runs, sixes, fours, highest score, best strike rate |
| Bowling | Most wickets, best economy, best bowling figures, most dot balls |
| Overall | Available overall and fantasy rankings, eligibility and scoring basis |

**Response** · Top three with photos and the remaining ranked rows from the same ranking. Include player and team IDs, main metric, supporting statistics, tie handling, sample minimums and pagination. Confirm structured figures such as wickets/runs and unbeaten scores.

```json
{"category":"MOST_RUNS","entries":[{"rank":1,"player_id":81,"display_name":"A. Rao","photo_url":null,"team_id":11,"team_name":"Falcons","value":144,"innings":6,"strike_rate":"132.11"}],"current_page":1,"last_page":1,"total":1}
```

### 10. Player profile from squad or leaderboard

**Reuse** · `GET /tournaments/42/statistics/players?player_id=81&include_matches=true&include_super_overs=0`. An existing Flutter screen looks for `data.players[]` by `player_id` and reads `data.data_availability.status`. The new profile uses static career values and match history.

| View | Request or scope to confirm | Fields needed |
|---|---|---|
| [Overview](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4634-8844) | Player ID, tournament or career scope, All / Leather / Tennis ball filter | Player name, photo, team, age if public, role, recent form with opponent, date, score, wickets and match ID |
| Batting career | Same scope and ball type | Matches, innings, runs, balls, highest score, not-outs, average, strike rate, fours, sixes, 50s, 100s, ducks, rank |
| Bowling and fielding | Same scope and ball type | Overs or legal balls, runs conceded, wickets, best figures, economy, strike rate, average, rank, three/five-wicket hauls, maidens, dots, catches, run-outs |
| [Matches](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4540-8332) | Public player ID, tournament search, page, per page | Tournament ID, name, logo, dates, runs, innings, strike rate, average and nested match ID, date, teams, score and dismissal status |
| Player Info | Public player ID | Display name, role, batting hand, bowling style, public biography, birth date or age if shareable, height and nationality |

**Confirm** · Which User read supports another player’s public career and cross-tournament history? The signed-in user’s own career endpoint cannot be assumed to cover this. Please distinguish unavailable information from a zero statistic.

```json
{"players":[{"player_id":81,"team_id":11,"display_name":"A. Rao","batting":{"runs":144,"innings":6},"bowling":null,"matches":[{"match_id":498,"tournament_id":42,"opponent_team_id":12,"runs":36,"balls":24,"not_out":true}]}],"data_availability":{"status":"AVAILABLE"}}
```

### 11. Tournament Prizes

**Connected** · `GET /tournaments/42/prizes`. The current view starts with sample amounts and uses award title matching. Missing awards may keep their sample amounts.

**Response** · Please confirm `data.prizes[]`, total pool, prize ID, title, rank where applicable, resolver code, active status, amount, currency, distribution mode and display order. Supply actual codes for best batter, best bowler and ranked team awards. Clarify shared ranks, inactive awards and empty prizes.

```json
{"tournament":{"id":42,"name":"City Cup"},"total_pool":"55000.00","prizes":[{"id":1,"resolver_code":"TOURNAMENT_WINNER","title":"Winner","rank":1,"amount":"50000.00","currency":"INR","status":1},{"id":2,"resolver_code":"BEST_BATTER","title":"Best Batter","rank":null,"amount":"5000.00","currency":"INR","status":1}]}
```

### 12. [Venues](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4634-8223)

**Reuse** · `GET /tournaments/42`. Another Flutter screen reads `venues[]` with `venue_name, location, is_primary`. The new tab displays a sample second stadium and fixed counts.

**Response** · Country grouping, venue ID, stadium, city, location, primary flag and tournament-specific count. Confirm which statuses count and how a venue tap can filter fixtures, for example by `venue_id` if supported.

```json
{"venues":[{"id":7,"venue_name":"Central Ground","city":"Hyderabad","location":"Hyderabad","country":"India","is_primary":true,"matches_count":6}]}
```

### 13. [Info](https://www.figma.com/design/7OYiUxUrVmWaeGGCIhyGk9/SPOTO?node-id=4634-8633)

**Reuse** · `GET /tournaments/42`, same payload as §3. Map Series → name, Host → host name or country, Duration → start/end dates, Format → competition format, Broadcaster → published broadcaster. Please clarify host meaning and whether broadcaster is configured per tournament. Flutter currently displays a fixed broadcaster.

### 14. Match detail from Featured or Matches

**Connected live flow** · `GET /matches/501/score`, plus scorecard, commentary, graphs, match leaderboards, engagement, predictions and predictor leaderboard. Reactions, cheers, check-in and prediction submission already have client calls. No replacement endpoints requested.

**Reuse** · `GET /matches/501` for fixture details. Please confirm the fields that select upcoming, live or completed views, resolved team IDs, scheduled start, venue, tournament ID, roster/captain context where authorized, official result and panel availability. Confirm which existing response provides each value. Match Info currently uses score data. Flutter must handle fixtures without a live score and keep completed results accessible.

### 15. Captain OTP · Eligible pre-match detail / My Match

**Documented, pending Flutter integration** · 9 December guide §11, [backend contract](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/docs/USER_MATCH_SCORE_API.md#captain-verification-otp). Applies to eligible Partner-linked matches. Standalone User referee bookings have a separate owner Start OTP.

**Request** · `POST /matches/501/captain-otp` with the captain’s own authenticated User session, no query and exactly this JSON body.

```json
{}
```

**HTTP 200** · Illustrative six-digit string, including a leading zero. The server resolves the team and slot. Each captain sees only their own code.

```json
{"success":true,"message":"Captain verification OTP issued.","data":{"match_id":501,"team_slot":"A","team_id":11,"otp":"012345","expires_at":"2026-12-16T14:55:00+05:30","verified":false}}
```

- After referee readiness and service eligibility, the captain explicitly requests a code. The referee verifies it. Both sides must be verified before the applicable toss or start. Issuance alone does not establish verification.
- The guide specifies ten minutes, five wrong attempts per challenge and five requests per minute per caller. Repeat requests can return the active code. Clear on expiry, leaving the screen, logout or known verification. Exclude credentials and codes from logging, analytics and storage.
- Handle 401 with login recovery, 404 as inaccessible, 409 with the server message and refreshed context, 422 as invalid input and 429 without automatic retries. No repeat challenge for an already live match during a valid extension.
- **Backend clarification only** · Point us to the existing authorized match or roster fields for captain identity and pre-match context. Please share sanitized Team A, Team B, readiness conflict and already-verified examples. No additional User verification mutation or status endpoint is assumed.

## What to return to the Flutter team

Please reply against A–I with **available / partial / unavailable**, the method and route, supported filters, exact response paths, role restrictions and one sanitized Postman example per distinct payload. For gaps, identify the planned source or mark the field unavailable so the app can hide it.

1. Include a tournament with multiple teams and venues, an upcoming match, a live innings, a completed result and an abandoned match. Include empty and later pages.
2. Include an ordinary spectator and an eligible captain example, a player with no stats, and a tournament without prizes or standings. Redact tokens, real OTPs and private player data.
3. Document error envelopes, field validation and retry behavior. A proposed validation example follows.

```json
{"success":false,"message":"Invalid tournament filter.","errors":{"tournament_id":["Select a valid tournament."]}}
```

**Flutter ownership** · Remove sample fallbacks, preserve IDs through navigation, scope related matches to the selected tournament, paginate, route by match status, connect existing services, and show empty/error states. The separate referee booking updates and payment gateway are outside this tournament handoff.
