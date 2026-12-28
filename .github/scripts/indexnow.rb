require "date"
require "json"
require "net/http"
require "open3"
require "rexml/document"
require "set"
require "time"
require "uri"
require "yaml"

INDEXNOW_ENDPOINT = "https://api.indexnow.org/indexnow"
CHECKPOINT = "indexnow/production"
PAGES_WORKFLOW = "dynamic/pages/pages-build-deployment"

def git(*args)
  output, error, status = Open3.capture3("git", *args)
  raise error.strip unless status.success?

  output
end

class SiteVersion
  SHARED_FILES = %w[
    _layouts/default.html _includes/header.html _includes/icon.html _includes/seo.html
    assets/abdul.webp
  ].freeze
  PROJECT_LINKS = "_includes/project-links.html"
  HOME_FILES = %w[_data/skills.yml _includes/project-card.html _includes/project-dialog.html].freeze
  ADMIN_SETTINGS = %w[url google_site_verification indexnow_key].freeze
  HOME_SETTINGS = %w[email resume].freeze
  Page = Struct.new(:source, :image)

  attr_reader :origin, :settings, :pages

  def initialize(revision)
    @revision = revision
    @settings = yaml(read("_config.yml"))
    site_url = URI.parse(settings.fetch("url"))
    unless site_url.scheme == "https" && site_url.host && site_url.port == 443 &&
           [nil, "", "/"].include?(site_url.path) && !site_url.userinfo &&
           !site_url.query && !site_url.fragment && [nil, "", "/"].include?(settings["baseurl"])
      raise "IndexNow expects the Jekyll url to be an HTTPS origin serving the site at /."
    end
    @origin = "https://#{site_url.host}"

    sources = git("ls-tree", "-r", "--name-only", "-z", revision).split("\0")
    @pages = {}
    home = front_matter("index.html") if sources.include?("index.html")
    @pages["/"] = Page.new("index.html", home["image"]) if indexable?(home)

    collection = settings.fetch("collections").fetch("projects")
    return unless collection["output"]

    sources.grep(%r{\A_projects/.+\.(?:md|markdown|mkdown|mkdn|mkd|html)\z}).each do |source|
      attributes = front_matter(source)
      next unless indexable?(attributes)

      document_path = source.delete_prefix("_projects/").delete_suffix(File.extname(source))
      permalink = attributes.fetch("permalink", collection.fetch("permalink"))
      path = permalink.gsub(/:(collection|name|path)\b/, {
        ":collection" => "projects", ":name" => File.basename(document_path), ":path" => document_path
      })
      unless path.match?(%r{\A/(?!/)[^\s?#:]*\z}) && !pages.key?(path)
        raise "Unsupported or duplicate project permalink #{path.inspect} in #{source}."
      end
      @pages[path] = Page.new(source, attributes["image"])
    end
  end

  def content_settings(path)
    ignored = path == "/" ? ADMIN_SETTINGS : ADMIN_SETTINGS + HOME_SETTINGS
    settings.reject { |name, _| ignored.include?(name) }
  end

  def content_files(path)
    page = pages.fetch(path)
    files = SHARED_FILES + [PROJECT_LINKS, page.source, "assets/#{page.image || "preview.png"}"]
    return files + ["_layouts/project.html"] unless path == "/"

    # The homepage renders every project as a card and as a case-study dialog.
    files + HOME_FILES + pages.values.flat_map do |project|
      [project.source, ("assets/#{project.image}" if project.image)].compact
    end
  end

  private

  def read(path)
    git("show", "#{@revision}:#{path}")
  end

  def yaml(text)
    YAML.safe_load(text, permitted_classes: [Date, Time], aliases: true) || {}
  end

  def front_matter(source)
    match = read(source).match(/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?$/m)
    yaml(match[1]) if match
  end

  def indexable?(attributes)
    attributes && !attributes["noindex"] && attributes["published"] != false
  end
end

def changes(previous, current, previous_sha, current_sha)
  return [current.pages.keys.sort, []] unless previous&.origin == current.origin

  changed_files = git("diff", "--no-renames", "--name-only", "-z", previous_sha, current_sha, "--").split("\0").to_set
  modified = current.pages.keys.select do |path|
    !previous.pages.key?(path) || previous.content_settings(path) != current.content_settings(path) ||
      current.pages[path] != previous.pages[path] ||
      (current.content_files(path) + previous.content_files(path)).any? { |file| changed_files.include?(file) }
  end
  [modified.sort, (previous.pages.keys - current.pages.keys).sort]
end

def request(method, url, headers: {}, payload: nil)
  uri = URI.parse(url)
  message = method.new(uri, headers)
  if payload
    message["Content-Type"] = "application/json; charset=utf-8"
    message.body = JSON.generate(payload)
  end

  Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 20) do |http|
    http.request(message)
  end
end

def github(path, payload: nil)
  url = "#{ENV.fetch('GITHUB_API_URL')}/repos/#{ENV.fetch('GITHUB_REPOSITORY')}#{path}"
  headers = {
    "Authorization" => "Bearer #{ENV.fetch('GH_TOKEN')}",
    "Accept" => "application/vnd.github+json",
    "User-Agent" => "Orbit-IndexNow"
  }
  method = payload ? Net::HTTP::Post : Net::HTTP::Get
  response = request(method, url, headers: headers, payload: payload)
  raise "GitHub API returned HTTP #{response.code} for #{path}." unless response.is_a?(Net::HTTPSuccess)

  JSON.parse(response.body)
end

def checkpoint?(sha)
  github("/commits/#{sha}/status?per_page=100").fetch("statuses").any? do |status|
    status["context"] == CHECKPOINT && status["state"] == "success"
  end
end

def checkpoint(sha, description)
  run_url = "#{ENV.fetch('GITHUB_SERVER_URL')}/#{ENV.fetch('GITHUB_REPOSITORY')}/actions/runs/#{ENV.fetch('GITHUB_RUN_ID')}"
  github("/statuses/#{sha}", payload: {
    context: CHECKPOINT, state: "success", description: description, target_url: run_url
  })
end

def verify_key(url, key)
  [0, 5, 15].each do |delay|
    sleep(delay)
    response = request(Net::HTTP::Get, url, headers: { "Cache-Control" => "no-cache" })
    return if response.code == "200" && response.body == key
  end
  raise "The live IndexNow key must return HTTP 200 with the exact key at #{url}."
end

def sitemap_urls(origin)
  response = request(Net::HTTP::Get, "#{origin}/sitemap.xml", headers: { "Cache-Control" => "no-cache" })
  raise "The live sitemap returned HTTP #{response.code}." unless response.code == "200"

  document = REXML::Document.new(response.body)
  REXML::XPath.match(document, "/s:urlset/s:url/s:loc", "s" => "http://www.sitemaps.org/schemas/sitemap/0.9")
    .map { |location| location.text.strip }.to_set
end

def retry_delay(header)
  return 30 unless header
  return header.to_i if header.match?(/\A\d+\z/)

  [(Time.httpdate(header) - Time.now).ceil, 0].max
rescue ArgumentError
  30
end

def submit(payload)
  2.times do |attempt|
    response = request(Net::HTTP::Post, INDEXNOW_ENDPOINT, payload: payload)
    case response.code
    when "200"
      return "IndexNow received the URLs (200)."
    when "202"
      return "IndexNow accepted the URLs; key validation is pending (202)."
    when "400"
      raise "IndexNow rejected the request format (400)."
    when "403"
      raise "IndexNow rejected the verification key (403). Check the deployed key file."
    when "422"
      raise "IndexNow rejected the URL host or key format (422). Check the Jekyll origin and key."
    when "429"
      delay = [1, retry_delay(response["Retry-After"])].max
      if attempt == 1 || delay > 60
        raise "IndexNow rate limited the request (429). Wait at least #{delay} seconds before rerunning."
      end
      warn "IndexNow rate limited the request (429). Retrying in #{delay} seconds."
      sleep(delay)
    else
      raise "IndexNow returned HTTP #{response.code}. The deployment was not checkpointed."
    end
  end
end

def notify
  deployments = github("/actions/runs?branch=main&status=success&per_page=100").fetch("workflow_runs")
  shas = deployments.select { |run| run["path"] == PAGES_WORKFLOW }.map { |run| run.fetch("head_sha") }.uniq
  current_sha = shas.first
  raise "No successful production Pages deployment was found on main." unless current_sha

  last_processed = shas.find { |sha| checkpoint?(sha) }
  if last_processed == current_sha
    puts "This production deployment has already been processed."
    return
  end

  current = SiteVersion.new(current_sha)
  key = current.settings["indexnow_key"]
  unless key.is_a?(String) && key.match?(/\A[A-Za-z0-9-]{8,128}\z/)
    raise "The latest successful deployment does not have a valid IndexNow key in _config.yml."
  end

  previous_sha = last_processed || shas[1]
  previous = SiteVersion.new(previous_sha) if previous_sha
  if previous_sha && !last_processed
    checkpoint(previous_sha, "Baseline from the previous successful Pages deployment.")
  end

  modified, deleted = changes(previous, current, previous_sha, current_sha)
  urls = (modified + deleted).map { |path| "#{current.origin}#{path}" }
  key_url = "#{current.origin}/#{key}.txt"
  verify_key(key_url, key)
  if urls.empty?
    puts "No canonical content URLs changed."
    checkpoint(current_sha, "No canonical content URLs changed.")
    return
  end
  raise "IndexNow accepts at most 10,000 URLs in one request." if urls.length > 10_000

  live_urls = sitemap_urls(current.origin)
  missing = modified.map { |path| "#{current.origin}#{path}" }.reject { |url| live_urls.include?(url) }
  raise "Changed pages are missing from the live sitemap: #{missing.join(', ')}" unless missing.empty?

  still_listed = deleted.map { |path| "#{current.origin}#{path}" }.select { |url| live_urls.include?(url) }
  raise "Removed pages are still in the live sitemap: #{still_listed.join(', ')}" unless still_listed.empty?

  puts "Submitting #{urls.length} canonical URL(s):"
  puts urls
  result = submit(host: URI.parse(current.origin).host, key: key, keyLocation: key_url, urlList: urls)
  puts result
  checkpoint(current_sha, result)
end

begin
  if ARGV.empty?
    notify
  elsif ARGV.length == 3 && ARGV.first == "--dry-run"
    previous_sha, current_sha = ARGV.drop(1).map do |ref|
      git("rev-parse", "--verify", "--end-of-options", "#{ref}^{commit}").strip
    end
    previous = SiteVersion.new(previous_sha)
    current = SiteVersion.new(current_sha)
    modified, deleted = changes(previous, current, previous_sha, current_sha)
    puts JSON.pretty_generate(
      added_or_modified: modified.map { |path| "#{current.origin}#{path}" },
      deleted: deleted.map { |path| "#{current.origin}#{path}" }
    )
  else
    abort "Usage: ruby .github/scripts/indexnow.rb [--dry-run BASE HEAD]"
  end
rescue StandardError => error
  abort "IndexNow: #{error.message}"
end
