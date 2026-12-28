# Abdul Razzaq’s portfolio

The Orbit portfolio runs on GitHub Pages with Jekyll. It includes a responsive homepage, five project case studies and a PDF résumé.

- Edit the homepage in `index.html`, skills in `_data/skills.yml`, and profile details and links in `_config.yml`.
- Update a project in `_projects/`. Its front matter supplies the card summary, case study intro, SEO metadata, and evidence links. Its Markdown supplies the technical write-up for the dialog and standalone page.
- Jekyll generates `/llms.txt` from the profile settings and project collection as an experimental directory of canonical links.
- To replace the résumé, update the PDF under `assets/` or set a new path in `_config.yml`. Both résumé links open the PDF in a new tab.
- `_review/` contains the PR screenshots and is excluded from the published site.

## Local preview

```sh
bundle install
bundle exec jekyll serve --host 127.0.0.1 --port 4000
```

Open [the local site](http://127.0.0.1:4000/). The homepage is served from `/` and case studies from `/projects/<project>/`.

## Publishing

GitHub Pages serves the repository root on `main`. `_config.yml` sets the public URL. Set `google_site_verification` there if needed, and submit [the sitemap](https://abdulrazzaq27.github.io/sitemap.xml) in Search Console after deployment.

## IndexNow

The **Notify IndexNow** workflow runs after GitHub’s built-in **pages build and deployment** workflow succeeds on `main`. The workflow uses Jekyll’s `url` in `_config.yml` for the site origin. Jekyll copies the root `<indexnow_key>.txt` file as a static asset. Keep that file’s name and exact UTF-8 contents in sync with `indexnow_key`. [IndexNow protocol](https://www.indexnow.org/documentation)

The workflow compares the latest successful production deployment with the last one it processed. On the first run it uses the previous successful Pages deployment as its baseline. It tracks the homepage and published project case studies, including their Jekyll layouts and includes. Project edits can also change the homepage because it renders project cards and dialogs. A route change produces an addition and a deletion. Workflow, README, and key-only changes produce no submissions. The `indexnow/production` commit status records the deployment once IndexNow accepts its URLs or the workflow finds no content changes.

Before posting, the workflow checks the live key file and sitemap. HTTP 200 means IndexNow received the URLs. HTTP 202 means the URLs were accepted and key validation is pending. For 403 or 422, correct the key, origin, or URLs before rerunning. For 429, the workflow honors `Retry-After` and retries once if the requested wait fits within 60 seconds. Failed submissions leave the prior checkpoint in place.

To retry a failed notification or process the latest successful deployment manually, select **Actions → Notify IndexNow → Run workflow** on `main` or run:

```sh
gh workflow run indexnow.yml --ref main
gh run list --workflow indexnow.yml --limit 5
```

To preview a commit range locally without contacting either API:

```sh
ruby .github/scripts/indexnow.rb --dry-run HEAD^ HEAD
```

At custom-domain cutover, update `url` in `_config.yml` and confirm the key file and sitemap work on the new host. The new canonical URLs are treated as additions for that host. Keep the old host’s redirects in place through the migration.
