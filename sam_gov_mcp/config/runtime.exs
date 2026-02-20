import Config

config :sam_gov_mcp,
  sam_api_key: System.get_env("SAM_API_KEY"),
  mcp_auth_token: System.get_env("MCP_AUTH_TOKEN")
