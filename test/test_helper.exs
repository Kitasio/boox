ExUnit.start()

Mox.defmock(Boox.MockLibrary, for: Boox.Library)
Application.put_env(:boox, :library, Boox.MockLibrary)
