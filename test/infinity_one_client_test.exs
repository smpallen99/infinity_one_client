defmodule InfinityOneClientTest do
  use ExUnit.Case
  doctest InfinityOneClient

  test "greets the world" do
    assert InfinityOneClient.hello() == :world
  end
end
