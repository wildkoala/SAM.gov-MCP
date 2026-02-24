defmodule SamGovMcp.Client do
  alias SamGovMcp.Schema.{SearchParams, SearchResponse}

  @callback search(SearchParams.t()) :: {:ok, SearchResponse.t()} | {:error, term()}

  @behaviour __MODULE__

  @impl true
  @spec search(SearchParams.t()) :: {:ok, SearchResponse.t()} | {:error, term()}
  def search(%SearchParams{} = params) do
    base_url = Application.fetch_env!(:sam_gov_mcp, :sam_api_base_url)
    query_params = SearchParams.to_query_params(params)

    opts =
      if String.starts_with?(base_url, "https") do
        [
          params: query_params,
          retry: false,
          connect_options: [
            transport_opts: [
              versions: [:"tlsv1.2"],
              verify: :verify_peer,
              cacerts: :public_key.cacerts_get(),
              customize_hostname_check: [
                match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
              ]
            ]
          ]
        ]
      else
        [params: query_params, retry: false]
      end

    case Req.get(base_url, opts) do
      {:ok, %Req.Response{status: 200, body: body}} when is_map(body) ->
        {:ok, SearchResponse.from_api(body)}

      {:ok, %Req.Response{status: 200, body: body}} when is_binary(body) ->
        case Jason.decode(body) do
          {:ok, decoded} -> {:ok, SearchResponse.from_api(decoded)}
          {:error, _} -> {:error, :invalid_json}
        end

      {:ok, %Req.Response{status: 401}} ->
        {:error, :unauthorized}

      {:ok, %Req.Response{status: 403}} ->
        {:error, :forbidden}

      {:ok, %Req.Response{status: 404}} ->
        {:error, :not_found}

      {:ok, %Req.Response{status: 429}} ->
        {:error, :rate_limited}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, {:unexpected_status, status, body}}

      {:error, reason} ->
        {:error, {:request_failed, reason}}
    end
  end

  @spec impl() :: module()
  def impl do
    Application.get_env(:sam_gov_mcp, :http_client, __MODULE__)
  end
end
