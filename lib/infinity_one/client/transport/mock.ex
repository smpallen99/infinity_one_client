defmodule InfinityOne.Client.Transport.Mock do
  @moduledoc """
  Mock transport for testing. Always returns `{:ok, %{mock: true, payload: payload}}`.

  Optionally records sent payloads in an Agent for assertion:

      InfinityOne.Client.Transport.Mock.start_link()
      # ... run code under test ...
      [payload | _] = InfinityOne.Client.Transport.Mock.calls()
      assert payload["text"] =~ "expected text"
      InfinityOne.Client.Transport.Mock.flush()

  The Agent is optional — the mock works without it; recording is best-effort.
  """

  @behaviour InfinityOne.Client.Transport

  @impl InfinityOne.Client.Transport
  def send(_config, payload) do
    if pid = Process.whereis(__MODULE__) do
      Agent.update(pid, &[payload | &1])
    end

    {:ok, %{mock: true, payload: payload}}
  end

  @doc "Start the optional recording Agent."
  def start_link(_opts \\ []) do
    Agent.start_link(fn -> [] end, name: __MODULE__)
  end

  @doc "Return all recorded payloads in send order (oldest first)."
  def calls do
    Agent.get(__MODULE__, &Enum.reverse/1)
  end

  @doc "Clear all recorded payloads."
  def flush do
    Agent.update(__MODULE__, fn _ -> [] end)
  end
end
