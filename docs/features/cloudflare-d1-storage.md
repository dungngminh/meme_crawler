# Cloudflare D1 Storage

## Summary
The crawler saves imgflip meme templates to the Cloudflare D1 database `meme_maker`. It replaces Appwrite. GitHub Actions crawls the trending page every two days, on each push to `master`, and on manual dispatch. A manual run can crawl all templates instead.

- Success: new templates are inserted, and known ones are updated in place.
- Empty: the run fails if the crawl finds no template.
- Error: the run fails on the first query that D1 rejects. Under Appwrite, runs stayed green while every save failed.

Status: shipped. The workflow reads two repository secrets:

| Secret | Value |
|---|---|
| `CLOUDFLARE_ACCOUNT_ID` | The Cloudflare account ID |
| `CLOUDFLARE_API_TOKEN` | An API token with the account permission D1 Edit |

## Implementation
- `schema.sql` defines the tables `meme` and `trending_meme`. Column names match the old Appwrite attributes. `needRotate` is stored as 0 or 1.
- `lib/io/d1_io.dart` sends one upsert per template to the D1 REST API. `detailUrl` is the unique key, so a template keeps its `id` between crawls. Under Appwrite, each crawl deleted the row and created a new `id`. An image size that could not be measured does not erase a known size.
- `bin/all_template_crawler.dart` fills `meme`. `bin/top_trending_meme_template_crawler.dart` fills `trending_meme`.
- `.github/workflows/daily_crawl_trending_meme_worker.yml` passes the secrets and the database ID.
- `lib/util/image_size_getter.dart` downloads each image once and measures it in memory. Range requests failed because imgflip's HEAD `content-length` can exceed the size of the file it serves.
- `lib/util/run_with_retry.dart` retries requests on network errors, status 429, and status 5xx.
- `test/image_size_getter_test.dart` covers an image with a wrong `content-length`.
- `test/d1_io_test.dart` covers the request sent to D1 and the failure on a rejected query.

Migration: 1970 `meme` rows and 830 `trending_meme` rows. Appwrite held 833 trending rows, and 3 were duplicates of another `detailUrl`. The newest of each was kept.

Follow-up: D1 has no public read API. Clients that read Appwrite directly need a Worker in front of D1.

## Changelog
- 2026-12-12: Fixed missing image sizes, added request retries, and added a manual run for all templates.
- 2026-12-12: Moved storage from Appwrite to Cloudflare D1, because Appwrite pauses inactive free projects.
