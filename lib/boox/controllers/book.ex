defmodule Boox.Controllers.Book do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    books = Boox.Library.get_books()
    html = generate_html(books)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  defp generate_html(books) do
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

    EEx.eval_string(template, books: books)
  end
end
