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

  test "each book contains a link" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    body = conn.resp_body
    list_items = String.split(body, "<li>")
    a_tags = String.split(body, "<a")

    assert length(list_items) == length(a_tags)
  end

  test "book links to /books/:uuid" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    hrefs =
      conn.resp_body
      |> String.split("<a href=\"")
      |> tl()
      |> Enum.map(&(String.split(&1, "\"") |> hd()))

    assert length(hrefs) >= 2

    for href <- hrefs do
      path_parts = String.split(href, "/", trim: true)
      assert ["books", uuid] = path_parts
      assert String.length(uuid) > 0
    end
  end

  test "book id is a valid UUID" do
    conn = conn(:get, "/books") |> Router.call(@opts)

    ids =
      conn.resp_body
      |> String.split("<a href=\"")
      |> tl()
      |> Enum.map(&(String.split(&1, "\"") |> hd()))
      |> Enum.map(fn href ->
        ["books", id] = String.split(href, "/", trim: true)
        id
      end)

    for id <- ids do
      assert match?({:ok, _}, UUID.info(id))
    end
  end

  test "books has authors" do
    conn = conn(:get, "/books") |> Router.call(@opts)
    body = conn.resp_body

    # Ensure there's at least one author tag
    assert body =~ ~s(<span class="author">)
  end
end
