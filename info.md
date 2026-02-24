# SAM.gov MCP Server

A server for interfacing with SAM.gov with natural language.

https://open.gsa.gov/api/get-opportunities-public-api/#getting-started

# Production Endpoint
https://api.sam.gov/opportunities/v2/search

# Authentication

SAM_API_KEY loaded from .env

## Search by award type:

https://api.sam.gov/prod/opportunities/v2/search?limit=1&api_key={User’s Public API Key}&postedFrom=01/01/2018&postedTo=05/10/2018&ptype=a&deptname=general