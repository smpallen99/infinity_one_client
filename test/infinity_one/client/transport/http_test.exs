defmodule InfinityOne.Client.Transport.HTTPTest do
  use ExUnit.Case, async: true

  alias InfinityOne.Client.{Config, Transport.HTTP}

  describe "send/2 — guard checks" do
    test "returns :missing_webhook_url when webhook_url is nil" do
      config = Config.new(webhook_url: nil)
      assert {:error, :missing_webhook_url} = HTTP.send(config, %{"text" => "test"})
    end

    test "returns :missing_webhook_url when webhook_url is empty string" do
      config = Config.new(webhook_url: "")
      assert {:error, :missing_webhook_url} = HTTP.send(config, %{"text" => "test"})
    end
  end

  describe "send/2 — HTTP posting (Bypass)" do
    setup do
      bypass = Bypass.open()
      {:ok, bypass: bypass}
    end

    test "returns {:ok, %{status: 200}} on success", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/hooks/token", fn conn ->
        Plug.Conn.send_resp(conn, 200, "ok")
      end)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/token"))
      assert {:ok, %{status: 200}} = HTTP.send(config, %{"text" => "hello"})
    end

    test "POSTs JSON-encoded payload with correct content-type", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/hooks/token", fn conn ->
        assert Plug.Conn.get_req_header(conn, "content-type") == ["application/json"]

        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["text"] == "alert text"

        Plug.Conn.send_resp(conn, 200, "ok")
      end)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/token"))
      assert {:ok, _} = HTTP.send(config, %{"text" => "alert text", "username" => "bot"})
    end

    test "returns error on non-2xx status", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/hooks/token", fn conn ->
        Plug.Conn.send_resp(conn, 400, "bad request")
      end)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/token"))
      assert {:error, %{http_status: 400, body: "bad request"}} = HTTP.send(config, %{})
    end

    test "returns error on 500", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/hooks/token", fn conn ->
        Plug.Conn.send_resp(conn, 500, "internal server error")
      end)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/token"))
      assert {:error, %{http_status: 500}} = HTTP.send(config, %{})
    end

    test "returns network_error on connection refused", %{bypass: bypass} do
      Bypass.down(bypass)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/token"))
      assert {:error, {:network_error, _reason}} = HTTP.send(config, %{"text" => "test"})
    end

    test "sends username field from payload", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/hooks/any", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["username"] == "log-monitor"
        Plug.Conn.send_resp(conn, 200, "")
      end)

      config = Config.new(webhook_url: endpoint(bypass, "/hooks/any"))
      assert {:ok, _} = HTTP.send(config, %{"text" => "hi", "username" => "log-monitor"})
    end
  end

  defp endpoint(bypass, path) do
    "http://localhost:#{bypass.port}#{path}"
  end
end
