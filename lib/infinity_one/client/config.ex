defmodule InfinityOne.Client.Config do
  @moduledoc """
  Configuration for an InfinityOne outbound client.

  Build with `new/1`:

      config = InfinityOne.Client.Config.new(
        webhook_url: "https://your-host/hooks/token",
        transport: InfinityOne.Client.Transport.HTTP,
        username: "log-monitor"
      )

  `transport` defaults to `InfinityOne.Client.Transport.Mock` so that code
  exercised in tests never accidentally posts to a real webhook.
  """

  alias InfinityOne.Client.Transport

  @enforce_keys []
  defstruct [
    :webhook_url,
    transport: Transport.Mock,
    username: "InfinityOne Log Monitor",
    icon_emoji: ":robot:",
    timeout_ms: 5_000
  ]

  @type t :: %__MODULE__{
          webhook_url: String.t() | nil,
          transport: module(),
          username: String.t(),
          icon_emoji: String.t(),
          timeout_ms: pos_integer()
        }

  @doc "Build a Config from a keyword list."
  def new(opts \\ []) do
    %__MODULE__{
      webhook_url: Keyword.get(opts, :webhook_url),
      transport: Keyword.get(opts, :transport, Transport.Mock),
      username: Keyword.get(opts, :username, "InfinityOne Log Monitor"),
      icon_emoji: Keyword.get(opts, :icon_emoji, ":robot:"),
      timeout_ms: Keyword.get(opts, :timeout_ms, 5_000)
    }
  end
end
