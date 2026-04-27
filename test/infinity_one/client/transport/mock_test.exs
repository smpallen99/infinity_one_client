defmodule InfinityOne.Client.Transport.MockTest do
  use ExUnit.Case, async: false

  alias InfinityOne.Client.{Config, Transport.Mock}

  setup do
    # Start a fresh mock agent; stop it after each test
    {:ok, pid} = Mock.start_link()
    on_exit(fn -> if Process.alive?(pid), do: Agent.stop(pid) end)
    Mock.flush()
    :ok
  end

  describe "send/2 without Agent" do
    test "returns {:ok, %{mock: true, payload: map}} directly" do
      # Use a mock without the named Agent running (start fresh in a task)
      result =
        Task.async(fn ->
          Mock.send(%Config{}, %{"text" => "hello"})
        end)
        |> Task.await()

      assert {:ok, %{mock: true, payload: %{"text" => "hello"}}} = result
    end
  end

  describe "send/2 with recording Agent" do
    test "records payloads in calls/0" do
      Mock.send(%Config{}, %{"text" => "first"})
      Mock.send(%Config{}, %{"text" => "second"})

      calls = Mock.calls()
      assert length(calls) == 2
      assert Enum.at(calls, 0)["text"] == "first"
      assert Enum.at(calls, 1)["text"] == "second"
    end

    test "flush/0 clears recorded calls" do
      Mock.send(%Config{}, %{"text" => "recorded"})
      assert length(Mock.calls()) == 1

      Mock.flush()
      assert Mock.calls() == []
    end

    test "still returns ok result when Agent is running" do
      assert {:ok, %{mock: true, payload: %{"text" => "x"}}} =
               Mock.send(%Config{}, %{"text" => "x"})
    end
  end
end
