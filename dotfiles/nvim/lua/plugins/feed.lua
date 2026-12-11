-- feed.nvim: RSS/Atom reader inside Neovim (replaces newsboat).
-- :Feed opens the index, :Feed update fetches, :Feed search / :Feed grep use
-- Telescope. The database lives in stdpath("data"), since ~/.config/nvim is
-- read-only. Needs curl, pandoc and ripgrep (home/common) and the xml + html
-- treesitter parsers (treesitter.lua). Run :checkhealth feed after installing.
-- After removing a feed here, run :Feed sync to drop it from the database.

-- Every URL in a group gets that group's tags.
local function tagged(tags, urls)
  local out = {}
  for _, url in ipairs(urls) do
    table.insert(out, { url, tags = tags })
  end
  return out
end

local feeds = {}
for _, group in ipairs({
  tagged({ "world" }, {
    "https://timesofindia.indiatimes.com/rssfeedstopstories.cms",
    "http://www.ecns.cn/rss/rss.xml",
    "https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml",
    "https://www.vanguardngr.com/feed/",
    "https://www.riotimesonline.com/feed/",
    "https://mexiconewsdaily.com/feed/",
    "https://www.japantimes.co.jp/feed/",
    "https://newsinfo.inquirer.net/feed",
    "https://www.egyptindependent.com/feed/",
    "https://e.vnexpress.net/rss",
    "https://www.tehrantimes.com/rss",
    "https://feeds.bbci.co.uk/news/uk/rss.xml",
    "https://www.france24.com/en/rss",
    "https://www.irrawaddy.com/rss/",
    "https://colombiareports.com/feed/",
    "https://notesfrompoland.com/feed/",
    "https://www.moroccoworldnews.com/feed/",
  }),
  tagged({ "norge" }, {
    "https://e24.no/rss",
    "https://www.nrk.no/toppsaker.rss",
    "https://www.finansforbundet.no/rss",
    "https://www.ssb.no/no/rss/",
    "https://www.nbim.no/no/nyheter-og-innsikt/presserom/pressemeldinger/",
    "https://www.regjeringen.no/no/aktuelt/rss/id2581966/?ownerid=833&term=",
  }),
  tagged({ "data" }, {
    "https://ourworldindata.org/atom.xml",
  }),
  tagged({ "ai" }, {
    "https://www.artificialintelligence-news.com/feed/",
    "https://lifearchitect.substack.com/feed",
  }),
}) do
  vim.list_extend(feeds, group)
end

return {
  "neo451/feed.nvim",
  cmd = "Feed",
  -- feed.nvim uses snacks.nvim for its picker/UI; without it every
  -- action warns "Snacks is not available"
  dependencies = { { "folke/snacks.nvim", opts = {} } },
  keys = {
    { "<leader>n", "<cmd>Feed<cr>", desc = "News (feed.nvim)" },
  },
  ---@module 'feed'
  ---@type feed.config
  opts = {
    feeds = feeds,
  },
}
