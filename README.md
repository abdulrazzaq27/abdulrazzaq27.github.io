# Abdul Razzaq’s portfolio

GitHub Pages uses Jekyll to serve this repository from the root of `main`. The homepage and project pages contain the full text and links in HTML. JavaScript handles the menu, active section, saved theme and print dialog.

## Edit the site

- Update contact links and site settings in `_config.yml`. Restart the preview server after changes.
- Add a Markdown file to `_projects/`. Its filename determines the URL. Use an existing project’s front matter as a guide. Omit the image fields and set a short `tagline` for a text-only feature.
- Edit skills in `_data/skills.yml` and experience and education in `index.html`.
- The résumé opens the browser’s print dialog. Choose **Save as PDF**. To offer a direct download, place an approved public file under `assets/` and set `resume` to its root-relative URL.
- `Abdul.png` is the original portrait. The site uses a smaller WebP and an SVG crop. Keep the original aspect ratio when replacing the WebP or adjust `_includes/portrait.html`.
- `_review/` holds PR screenshots and stays out of the published site.

## Preview and verify

With Ruby and Bundler installed, run these commands from the repository root.

```sh
bundle install
bundle exec jekyll serve --host 127.0.0.1 --port 4000
```

Open http://127.0.0.1:4000/ and check the mobile menu, keyboard focus, both themes, print preview, project links and a missing URL. In a second terminal with Node.js and Chromium available, run the optional local checks.

```sh
JEKYLL_ENV=production bundle exec jekyll build --destination _site
node --check script.js
npx --yes lighthouse http://127.0.0.1:4000/ --chrome-flags="--headless" --output-path=/tmp/portfolio-mobile.html
npx --yes lighthouse http://127.0.0.1:4000/ --preset=desktop --chrome-flags="--headless" --output-path=/tmp/portfolio-desktop.html
```

## Deployment and search

Merge the reviewed branch into `main`. Keep Pages configured to deploy from the root of that branch. The development server uses a local URL. Published canonical links and the sitemap use the configured HTTPS origin.

For Search Console HTML-tag verification, set `google_site_verification` to the tag's content value, deploy, and verify the URL-prefix property. Submit [sitemap.xml](https://abdulrazzaq27.github.io/sitemap.xml) and inspect the homepage and project URLs. Check the published structured data and monitor field performance once traffic is available.
