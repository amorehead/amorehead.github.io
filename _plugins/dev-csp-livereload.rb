# Development-only: al_folio_core's <head> sets a Content-Security-Policy that allows
# scripts and connections from 'self' and https: only. `jekyll serve --livereload` loads
# its script and opens its websocket on another port over http:/ws:, which that policy
# blocks, so the browser never reloads. Production builds are left untouched.
#
# This rewrites the rendered meta tag instead of overriding the gem's head.liquid, so it
# keeps working (or becomes a harmless no-op) when the gem updates its template.
module DevCspLivereload
  CSP_META = /(<meta\s+http-equiv="Content-Security-Policy"\s+content=")([^"]*)(")/i
  DIRECTIVES = %w[script-src connect-src].freeze

  def self.relax(html)
    return html unless html.include?('Content-Security-Policy')

    html.sub(CSP_META) do
      prefix, policy, suffix = Regexp.last_match.captures
      DIRECTIVES.each do |directive|
        policy = policy.sub(/(#{directive}[^;]*)/) { |d| d.include?(' ws:') ? d : "#{d} http: ws:" }
      end
      "#{prefix}#{policy}#{suffix}"
    end
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |item|
  next unless Jekyll.env == 'development'
  next unless item.output_ext == '.html' && item.output

  item.output = DevCspLivereload.relax(item.output)
end
