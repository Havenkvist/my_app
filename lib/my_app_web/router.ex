defmodule MyAppWeb.Router do
  use MyAppWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, {MyAppWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", MyAppWeb do
    pipe_through :browser

    get "/", PageController, :home
    # ⬇️ ADD THE GENERATED LINES HERE
    live "/todos", TodoLive.Index, :index
    live "/todos/new", TodoLive.Form, :new
    live "/todos/:id", TodoLive.Show, :show
    live "/todos/:id/edit", TodoLive.Form, :edit
  end

  # Other scopes may use custom stacks.
  # scope "/api", MyAppWeb do
  #   pipe_through :api
  # end
end
