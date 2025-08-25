# This starts the :plug_cowboy application and its dependencies (like :cowboy)
# before any test files are compiled, making behaviours like :cowboy_websocket_handler
# available to the compiler.
Application.ensure_all_started(:plug_cowboy)

ExUnit.start()

Mox.defmock(Boox.MockLibrary, for: Boox.Library)
Application.put_env(:boox, :library, Boox.MockLibrary)
