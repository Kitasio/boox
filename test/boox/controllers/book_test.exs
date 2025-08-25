defmodule Boox.Controllers.BookTest do
  alias Boox.Router
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  @opts Router.init([])

  test "returns 200 status code" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    assert conn.status == 200
  end

  test "returns html response" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    assert conn.state == :sent
    assert get_resp_header(conn, "content-type") == ["text/html; charset=utf-8"]
  end

  test "contains html unordered list" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    assert conn.resp_body =~ "<ul>"
  end

  test "has multiple books in the list" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    body = conn.resp_body
    list_items = String.split(body, "<li>")
    assert length(list_items) > 2
  end
end
