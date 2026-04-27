defmodule InfinityOne.ClientTest do
  use ExUnit.Case, async: true

  alias InfinityOne.Client
  alias InfinityOne.Client.{Config, Message}

  describe "send_message/2" do
    test "dispatches to mock transport and returns ok result" do
      config = Config.new()
      message = Message.new(text: "hello from tests")

      assert {:ok, %{mock: true, payload: payload}} = Client.send_message(config, message)
      assert payload["text"] == "hello from tests"
    end

    test "payload includes config username when message has none" do
      config = Config.new(username: "bot-user")
      message = Message.new(text: "test")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["username"] == "bot-user"
    end

    test "message username overrides config username" do
      config = Config.new(username: "config-user")
      message = Message.new(text: "test", username: "msg-user")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["username"] == "msg-user"
    end

    test "payload includes config icon_emoji when message has none" do
      config = Config.new(icon_emoji: ":fire:")
      message = Message.new(text: "alert")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["icon_emoji"] == ":fire:"
    end

    test "message icon_emoji overrides config icon_emoji" do
      config = Config.new(icon_emoji: ":robot:")
      message = Message.new(text: "alert", icon_emoji: ":warning:")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["icon_emoji"] == ":warning:"
    end

    test "payload omits nil optional fields" do
      config = Config.new()
      message = Message.new(text: "minimal")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      refute Map.has_key?(payload, "channel")
      refute Map.has_key?(payload, "icon_url")
      refute Map.has_key?(payload, "attachments")
    end

    test "payload includes channel when set" do
      config = Config.new()
      message = Message.new(text: "test", channel: "#alerts")

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["channel"] == "#alerts"
    end

    test "non-empty attachments appear in payload" do
      config = Config.new()
      attachments = [%{"text" => "detail"}]
      message = Message.new(text: "with attachment", attachments: attachments)

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      assert payload["attachments"] == attachments
    end

    test "empty attachments list omitted from payload" do
      config = Config.new()
      message = Message.new(text: "no attachments", attachments: [])

      {:ok, %{payload: payload}} = Client.send_message(config, message)
      refute Map.has_key?(payload, "attachments")
    end

    test "HTTP transport returns :missing_webhook_url when no URL configured" do
      config = Config.new(transport: InfinityOne.Client.Transport.HTTP)
      message = Message.new(text: "test")

      assert {:error, :missing_webhook_url} = Client.send_message(config, message)
    end
  end
end
