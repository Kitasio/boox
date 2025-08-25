defmodule Boox.Library do
  @callback get_books(opts :: list()) :: list()

  def get_books(opts \\ []), do: impl().get_books(opts)
  defp impl, do: Application.get_env(:boox, :library, Boox.LibraryImpl)
end
