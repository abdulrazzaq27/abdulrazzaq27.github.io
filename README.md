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
