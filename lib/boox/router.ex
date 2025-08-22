defmodule Boox.Router do
  use Plug.Router

  plug(:match)
  plug(:dispatch)

  get("/hello", to: Boox.Controllers.Hello)
  get("/books", to: Boox.Controllers.Book)

  match _ do
    send_resp(conn, 404, "Not Found")
  end
end
