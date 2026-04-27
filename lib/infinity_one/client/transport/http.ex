defmodule InfinityOne.Client.Transport.HTTP do
  @moduledoc """
  HTTP transport for posting to InfinityOne incoming webhooks.

  Not yet implemented. Returns `{:error, :not_implemented}` until an HTTP
  client dependency (e.g. `:req`, `:finch`, or `:httpoison`) is wired in and
  this module is filled out.

  When implemented, this transport will:
  1. JSON-encode the payload map.
  2. POST to `config.webhook_url` with `Content-Type: application/json`.
  3. Return `{:ok, response}` or `{:error, reason}`.

  Switch to this transport by setting `transport: InfinityOne.Client.Transport.HTTP`
  in your Config and providing a real `webhook_url`.
  """

  @behaviour InfinityOne.Client.Transport

  @impl InfinityOne.Client.Transport
  def send(_config, _payload) do
    {:error, :not_implemented}
  end
end
