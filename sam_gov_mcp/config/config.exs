import Config

config :sam_gov_mcp,
  sam_api_base_url: "https://api.sam.gov/opportunities/v2/search",
  http_client: SamGovMcp.Client

import_config "#{config_env()}.exs"
