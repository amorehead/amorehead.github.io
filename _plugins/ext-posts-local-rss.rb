# Site-specific extension of the al_ext_posts gem: lets an `external_sources` entry
# read its RSS feed from a committed local snapshot instead of fetching it over HTTP.
#
#   external_sources:
#     - name: substack.com
#       rss_url: https://amorehead.substack.com/feed
#       rss_file: substack.rss   # refresh with `bin/refresh-rss`
#
# Substack rejects feed requests from CI runners, so the deploy build reads the
# snapshot. Entries without `rss_file` keep the gem's normal HTTP behavior, and all
# post creation (titles, slugs, metadata) is still done by the gem.
require 'al_ext_posts'

module AlExtPostsLocalRss
  def fetch_from_rss(site, src)
    return super unless src['rss_file']

    rss_file = site.in_source_dir(src['rss_file'])
    unless File.exist?(rss_file)
      Jekyll.logger.warn 'ExtPosts:', "RSS snapshot #{src['rss_file']} not found for #{src['rss_url']}; " \
                                      "create it with `curl #{src['rss_url']} > #{src['rss_file']}` (or bin/refresh-rss)."
      return
    end

    begin
      feed = Feedjira.parse(File.read(rss_file))
    rescue StandardError => e
      Jekyll.logger.warn 'ExtPosts:', "Error parsing RSS snapshot #{src['rss_file']} - #{e.message}"
      return
    end
    process_entries(site, src, feed.entries)
  end
end

AlExtPosts::ExternalPostsGenerator.prepend(AlExtPostsLocalRss)
