defmodule Boox.Controllers.Book do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    html = EEx.eval_string("<div>Hello <%= name %></div>", name: "Alice")

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end
end
