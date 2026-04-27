defmodule InfinityOne.Client.Transport.HTTP do
  @moduledoc """
  HTTP transport for posting to InfinityOne incoming webhooks.

  Encodes the payload as JSON and POSTs to `config.webhook_url`.
  Returns `{:ok, %{status: code}}` on 2xx or `{:error, reason}` otherwise.

  Switch to this transport in production by building a Config with:

      config = InfinityOne.Client.Config.new(
        webhook_url: System.fetch_env!("INFINITY_ONE_WEBHOOK_URL"),
        transport: InfinityOne.Client.Transport.HTTP
      )

  Errors returned:
    * `{:error, :missing_webhook_url}` — webhook_url is nil or empty
    * `{:error, %{http_status: n, body: str}}` — non-2xx HTTP response
    * `{:error, {:network_error, reason}}` — connection, timeout, or DNS failure
    * `{:error, {:json_encode_error, reason}}` — payload could not be JSON-encoded
  """

  @behaviour InfinityOne.Client.Transport

  alias InfinityOne.Client.Config

  @impl InfinityOne.Client.Transport
  def send(%Config{webhook_url: url}, _payload) when url in [nil, ""] do
    {:error, :missing_webhook_url}
  end

  def send(%Config{webhook_url: url, timeout_ms: timeout}, payload) do
    case Jason.encode(payload) do
      {:ok, json_body} -> post(url, json_body, timeout)
      {:error, reason} -> {:error, {:json_encode_error, reason}}
    end
  end

  defp post(url, json_body, timeout) do
    case Req.post(url,
           body: json_body,
           headers: [{"content-type", "application/json"}],
           receive_timeout: timeout,
           retry: false
         ) do
      {:ok, %Req.Response{status: status}} when status in 200..299 ->
        {:ok, %{status: status}}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, %{http_status: status, body: to_string(body)}}

      {:error, exception} ->
        {:error, {:network_error, Exception.message(exception)}}
    end
  end
end
