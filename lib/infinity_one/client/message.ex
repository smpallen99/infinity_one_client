defmodule InfinityOne.Client.Message do
  @moduledoc """
  Outbound message model for InfinityOne incoming webhooks.

  Build with `new/1`:

      msg = InfinityOne.Client.Message.new(
        text: "Alert: something failed",
        username: "monitor-bot"
      )

  `to_payload/2` converts a Message and Config into the map that the transport
  sends. Field merging: message-level fields take precedence over config defaults.
  """

  alias InfinityOne.Client.Config

  defstruct [
    :text,
    :channel,
    :username,
    :icon_emoji,
    :icon_url,
    attachments: []
  ]

  @type t :: %__MODULE__{
          text: String.t() | nil,
          channel: String.t() | nil,
          username: String.t() | nil,
          icon_emoji: String.t() | nil,
          icon_url: String.t() | nil,
          attachments: list()
        }

  @doc "Build a Message from a keyword list."
  def new(opts \\ []) do
    %__MODULE__{
      text: Keyword.get(opts, :text),
      channel: Keyword.get(opts, :channel),
      username: Keyword.get(opts, :username),
      icon_emoji: Keyword.get(opts, :icon_emoji),
      icon_url: Keyword.get(opts, :icon_url),
      attachments: Keyword.get(opts, :attachments, [])
    }
  end

  @doc """
  Convert a Message and Config into the webhook POST payload map.
  Message-level fields override Config defaults. Nil fields are omitted.
  """
  def to_payload(%__MODULE__{} = msg, %Config{} = config) do
    %{}
    |> put_required("text", msg.text)
    |> put_if_present("channel", msg.channel)
    |> put_if_present("username", msg.username || config.username)
    |> put_if_present("icon_emoji", msg.icon_emoji || config.icon_emoji)
    |> put_if_present("icon_url", msg.icon_url)
    |> put_if_present("attachments", nonempty(msg.attachments))
  end

  defp put_required(map, key, value), do: Map.put(map, key, value)
  defp put_if_present(map, _key, nil), do: map
  defp put_if_present(map, key, value), do: Map.put(map, key, value)
  defp nonempty([]), do: nil
  defp nonempty(list), do: list
end
