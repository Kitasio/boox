defmodule Boox.Library do
  def get_books do
    [
      %{
        id: "550e8400-e29b-41d4-a716-446655440000",
        title: "The Hobbit",
        author: "J.R.R. Tolkien"
      },
      %{
        id: "123e4567-e89b-12d3-a456-426614174000",
        title: "Dune",
        author: "Frank Herbert"
      }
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
        <li>
          <a href="/books/<%= book.id %>">
            <%= book.title %>
            by <span class="author"><%= book.author %></span>
          </a>
        </li>
      <% end %>
      </ul>
    """

    html = EEx.eval_string(template, books: books)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end
end
