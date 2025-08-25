defmodule Boox.LibraryImplTest do
  use ExUnit.Case, async: true

  # This is a mock WebSocket handler that sends a payload when a client connects.
  defmodule MockWSServer do
    @behaviour :cowboy_websocket_handler

    def init(req, _state) do
      # Send a response immediately upon connection.
      body = Boox.LibraryImplTest.sample_json_body()
      # Upgrade the connection and send one text frame.
      {:upgrade, :protocol, :cowboy_websocket, req, {__MODULE__, {body}}}
    end

    # Once upgraded, send the payload and close.
    def websocket_init({payload}, req, state) do
      {:reply, {:text, payload}, req, state, :hibernate}
    end

    # The client may close the connection, which is fine.
    def websocket_handle({:close, _, _}, req, state), do: {:ok, req, state}
    # Ignore other frames for this simple test.
    def websocket_handle(_data, req, state), do: {:ok, req, state}
    def websocket_info(_info, req, state), do: {:ok, req, state}
  end

  def sample_json_body,
    do:
      ~s([{"id": "550e8400-e29b-41d4-a716-446655440000", "title": "The Hobbit", "author": "J.R.R. Tolkien"}])

  setup do
    # Start a server that dispatches `/books` to our mock WebSocket handler.
    dispatch = :cowboy_router.compile([{:_, [{"/books", MockWSServer, []}]}])
    # Find an available port.
    {:ok, socket} = :gen_tcp.listen(0, [:binary, packet: :raw, active: false])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)

    server_ref = make_ref()

    {:ok, _pid} =
      :cowboy.start_clear(server_ref, [{:port, port}], %{
        env: %{dispatch: dispatch}
      })

    on_exit(fn -> :cowboy.stop_listener(server_ref) end)

    {:ok, %{port: port}}
  end

  test "get_books/1 fetches books via WebSocket", %{port: port} do
    # The implementation will need to be configured with the test server's URL.
    opts = [ws_url: "ws://localhost:#{port}/books"]
    result = Boox.LibraryImpl.get_books(opts)

    expected = [
      %{id: "550e8400-e29b-41d4-a716-446655440000", title: "The Hobbit", author: "J.R.R. Tolkien"}
    ]

    assert result == expected
  end
end
