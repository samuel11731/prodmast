defmodule ProdmastWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use ProdmastWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block

  def app(assigns) do
    ~H"""
    <nav class="fixed top-0 left-0 right-0 z-50 bg-white border-b border-brand-border px-4 sm:px-6">
      <div class="mx-auto max-w-6xl">
        <div class="flex items-center justify-between py-4 gap-2">
          <%!-- Logo --%>
          <a href="/" class="flex items-center gap-2 no-underline shrink-0">
            <img src="/images/podmastlogo.png" alt="Logo" class="w-12 h-8 sm:w-18 sm:h-12" />
            <span class="text-brand-dark font-semibold text-md sm:text-lg hidden sm:inline">
              Prodmast
            </span>
          </a>

          <%!-- Nav Links --%>
          <ul class="hidden md:flex items-center gap-8 list-none m-0 p-0">
            <li>
              <a
                href="#home"
                class="relative pb-1 text-sm font-medium text-gray-600 transition-colors hover:text-brand-green group"
              >
                Home
                <span class="absolute bottom-0 left-0 h-[2px] w-0 bg-brand-green transition-all duration-300 group-hover:w-full">
                </span>
              </a>
            </li>
            <li>
              <a
                href="#about"
                class="relative pb-1 text-sm font-medium text-gray-600 transition-colors hover:text-brand-green group"
              >
                About
                <span class="absolute bottom-0 left-0 h-[2px] w-0 bg-brand-green transition-all duration-300 group-hover:w-full">
                </span>
              </a>
            </li>
            <li>
              <a
                href="#services"
                class="relative pb-1 text-sm font-medium text-gray-600 transition-colors hover:text-brand-green group"
              >
                Services
                <span class="absolute bottom-0 left-0 h-[2px] w-0 bg-brand-green transition-all duration-300 group-hover:w-full">
                </span>
              </a>
            </li>
            <li>
              <a
                href="#contact"
                class="relative pb-1 text-sm font-medium text-gray-600 transition-colors hover:text-brand-green group"
              >
                Contact
                <span class="absolute bottom-0 left-0 h-[2px] w-0 bg-brand-green transition-all duration-300 group-hover:w-full">
                </span>
              </a>
            </li>
          </ul>

          <%!-- CTA Buttons --%>
          <%= if @current_scope && @current_scope.user do %>
            <div class="flex items-center gap-2 sm:gap-4 shrink-0">
              <span class="text-sm sm:text-lg font-bold text-brand-green bg-slate-100 px-3 py-1 sm:px-4 sm:py-1 rounded-full whitespace-nowrap inline-block max-w-[80px] sm:max-w-none truncate">
                {@current_scope.user.full_name}
              </span>
              <.link
                href={~p"/users/log-out"}
                method="delete"
                class="btn btn-primary px-3 py-1.5 sm:px-5 sm:py-2 text-[11px] sm:text-sm shrink-0 whitespace-nowrap"
              >
                Log out
              </.link>
            </div>
          <% else %>
            <div class="group relative flex items-center gap-0 bg-gray-100 p-1 rounded-full shrink-0 overflow-hidden">
              <div class="absolute inset-y-1 left-1 w-[calc(50%-4px)] bg-[#0c363c] rounded-full transition-transform duration-300 ease-in-out group-has-[a:last-child:hover]:translate-x-full">
              </div>

              <.link
                href={~p"/users/log-in"}
                class="relative z-10 px-2 py-1 sm:px-5 sm:py-2 text-[11px] sm:text-sm font-medium whitespace-nowrap text-white transition-colors duration-300 group-has-[a:last-child:hover]:text-gray-600"
              >
                Log in
              </.link>
              <.link
                href={~p"/users/register"}
                class="relative z-10 px-2 py-1 sm:px-5 sm:py-2 text-[11px] sm:text-sm font-medium whitespace-nowrap text-gray-600 transition-colors duration-300 hover:text-white"
              >
                Sign up
              </.link>
            </div>
          <% end %>
        </div>
      </div>
    </nav>

    <main class="pt-0 md:pt-4">
      {render_slot(@inner_block) || @inner_content}
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
