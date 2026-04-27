defmodule InfinityOne.Client.Transport do
  @moduledoc """
  Behaviour for outbound message transports.

  Implementations receive a Config struct and a plain payload map, and return
  {:ok, term} on success or {:error, term} on failure.

  The payload map is already formatted by Message.to_payload/2 before being
  handed to the transport. Transports are responsible only for delivery
  mechanics (encoding, network, retries) — not formatting.
  """

  alias InfinityOne.Client.Config

  @callback send(config :: Config.t(), payload :: map()) ::
              {:ok, term()} | {:error, term()}
end
