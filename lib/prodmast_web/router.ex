defmodule ProdmastWeb.Router do
  use ProdmastWeb, :router

  import ProdmastWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ProdmastWeb.Layouts, :root}
    plug :put_layout, html: {ProdmastWeb.Layouts, :app}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", ProdmastWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/start", PageController, :start
  end

  # Other scopes may use custom stacks.
  # scope "/api", ProdmastWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:prodmast, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ProdmastWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", ProdmastWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{ProdmastWeb.UserAuth, :require_authenticated}] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
      live "/dashboard", DashboardLive, :index
      live "/send", UserLive.SendLive, :index
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", ProdmastWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{ProdmastWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Auth, :register
      live "/users/log-in", UserLive.Auth, :login
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
