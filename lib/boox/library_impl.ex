defmodule Boox.LibraryImpl do
  @behaviour Boox.Library

  @impl true
  def get_books(_opts) do
    []
  end
end
