defmodule Boox.Library do
  def get_books do
    [
      %{title: "The Hobbit"},
      %{title: "Dune"}
    ]
  end
end

defmodule Boox.Controllers.Book do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    books = Boox.Library.get_books()

    template = """
      <ul>
      <%= for book <- books do %>
        <li><%= book.title %></li>
      <% end %>
      </ul>
    """

    html = EEx.eval_string(template, books: books)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end
end
