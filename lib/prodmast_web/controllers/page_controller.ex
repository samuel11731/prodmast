defmodule ProdmastWeb.PageController do
  use ProdmastWeb, :controller

  def home(conn, _params) do
    render(conn, :home, chart_data: [100, 56, 20, 64])
  end

  def start(conn, _params) do
    redirect(conn, to: ~p"/dashboard")
  end
end
