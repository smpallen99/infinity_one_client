defmodule InfinityOne.Client do
  @moduledoc """
  Outbound client for posting messages to InfinityOne incoming webhooks.

  ## Usage

      config = InfinityOne.Client.Config.new(
        webhook_url: "https://your-host/hooks/token",
        transport: InfinityOne.Client.Transport.HTTP
      )

      message = InfinityOne.Client.Message.new(
        text: "Alert: DBConnection queue exhausted on HQUCX"
      )

      {:ok, _response} = InfinityOne.Client.send_message(config, message)

  In tests, use the default `InfinityOne.Client.Transport.Mock` transport:

      config = InfinityOne.Client.Config.new()
      {:ok, %{mock: true, payload: payload}} = InfinityOne.Client.send_message(config, message)
      assert payload["text"] =~ "Alert"

  ## Transports

  - `InfinityOne.Client.Transport.Mock` — default; returns payload as result; no network calls.
  - `InfinityOne.Client.Transport.HTTP` — posts JSON to `config.webhook_url` via HTTP.
    Returns `{:ok, %{status: n}}` on 2xx, `{:error, %{http_status: n, body: str}}` on
    non-2xx, `{:error, {:network_error, reason}}` on connection/timeout failure,
    or `{:error, :missing_webhook_url}` when no URL is configured.
  """

  alias InfinityOne.Client.{Config, Message}

  @doc """
  Send `message` using the transport configured in `config`.

  Returns `{:ok, response}` or `{:error, reason}`. The shape of `response`
  depends on the transport; the Mock transport returns `%{mock: true, payload: map}`.
  """
  def send_message(%Config{} = config, %Message{} = message) do
    payload = Message.to_payload(message, config)
    config.transport.send(config, payload)
  end
end
