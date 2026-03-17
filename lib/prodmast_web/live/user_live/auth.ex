defmodule ProdmastWeb.UserLive.Auth do
  use ProdmastWeb, :live_view

  alias Prodmast.Accounts
  alias Prodmast.Accounts.User

  @impl true
  def render(assigns) do
    ~H"""
    <div class="auth-page">
      <div class={["auth-card", @live_action == :register && "flipped"]}>

    <!-- LEFT: Login Form -->
        <div class="form-side login-side">
          <.link
            navigate={~p"/"}
            class="group absolute top-6 left-6 bg-slate-500 rounded-full text-white hover:text-[#0c363c] transition-colors p-2 z-20 flex items-center justify-center"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              fill="none"
              viewBox="0 0 24 24"
              stroke-width="2.5"
              stroke="currentColor"
              class="size-4"
            >
              <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 19.5 8.25 12l7.5-7.5" />
            </svg>
            <!-- Tooltip -->
            <span class="absolute left-full ml-3 top-1/2 -translate-y-1/2 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap bg-gray-800 text-white text-xs font-semibold rounded py-1.5 px-3 pointer-events-none shadow-md">
              Back to Home Page
            </span>
          </.link>
          <div class="form-inner-wrapper">
            <p class="form-tag">Welcome back</p>
            <h1 class="form-heading">Sign In</h1>

            <%= if msg = Phoenix.Flash.get(@flash, :error) do %>
              <p class="text-[#ef4444] text-[13px] font-semibold mb-4 bg-[#ef4444]/10 p-3 rounded-md border border-[#ef4444]/20 flex items-center gap-2">
                <.icon name="hero-exclamation-circle" class="size-5 shrink-0" />
                {msg}
              </p>
            <% end %>
            <%= if msg = Phoenix.Flash.get(@flash, :info) do %>
              <p class="text-[#0c363c] text-[13px] font-semibold mb-4 bg-[#0c363c]/10 p-3 rounded-md border border-[#0c363c]/20 flex items-center gap-2">
                <.icon name="hero-information-circle" class="size-5 shrink-0" />
                {msg}
              </p>
            <% end %>

            <.form
              for={@login_form}
              id="login_form"
              action={~p"/users/log-in"}
              phx-submit="submit_login"
              phx-trigger-action={@trigger_submit}
              class="space-y-4"
            >
              <div class="field">
                <label>Name or Email</label>
                <input
                  type="text"
                  name="user[email]"
                  value={@login_form[:email].value}
                  placeholder="you@example.com"
                  required
                  class="auth-input"
                />
              </div>
              <div class="field">
                <label>Password</label>
                <input
                  type="password"
                  name="user[password]"
                  value={@login_form[:password].value}
                  placeholder="••••••••"
                  required
                  class="auth-input"
                />
              </div>
              <button type="submit" class="btn-primary">Log In</button>
            </.form>

            <p class="switch-link mt-6 text-sm text-gray-600">
              Don't have an account?
              <.link patch={~p"/users/register"} class="font-bold hover:underline">Create new</.link>
            </p>
          </div>
        </div>

    <!-- RIGHT: Register Form -->
        <div class="form-side register-side">
          <.link
            navigate={~p"/"}
            class="group absolute top-6 right-8 bg-slate-500 rounded-full text-white hover:text-[#0c363c] transition-colors p-2 z-20 flex items-center justify-center"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              fill="none"
              viewBox="0 0 24 24"
              stroke-width="1.5"
              stroke="currentColor"
              class="size-4"
            >
              <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
            </svg>
            <!-- Tooltip -->
            <span class="absolute right-full mr-3 top-1/2 -translate-y-1/2 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap bg-gray-800 text-white text-xs font-semibold rounded py-1.5 px-3 pointer-events-none shadow-md">
              Back to Home Page
            </span>
          </.link>
          <div class="form-inner-wrapper">
            <p class="form-tag">Join us</p>
            <h1 class="form-heading">Create Account</h1>

            <%= if msg = Phoenix.Flash.get(@flash, :error) do %>
              <p class="text-[#ef4444] text-[13px] font-semibold mb-4 bg-[#ef4444]/10 p-3 rounded-md border border-[#ef4444]/20 flex items-center gap-2">
                <.icon name="hero-exclamation-circle" class="size-5 shrink-0" />
                {msg}
              </p>
            <% end %>
            <%= if msg = Phoenix.Flash.get(@flash, :info) do %>
              <p class="text-[#0c363c] text-[13px] font-semibold mb-4 bg-[#0c363c]/10 p-3 rounded-md border border-[#0c363c]/20 flex items-center gap-2">
                <.icon name="hero-information-circle" class="size-5 shrink-0" />
                {msg}
              </p>
            <% end %>

            <.form
              for={@reg_form}
              id="registration_form"
              phx-submit="save_register"
              phx-change="validate_register"
              class="space-y-4"
            >
              <div class="field">
                <label>Full Name</label>
                <.input
                  field={@reg_form[:full_name]}
                  type="text"
                  placeholder="Your name"
                  class="auth-input"
                  required
                />
              </div>
              <div class="field">
                <label>Email</label>
                <.input
                  field={@reg_form[:email]}
                  type="email"
                  placeholder="you@example.com"
                  class="auth-input"
                  required
                />
              </div>
              <div class="field">
                <label>Password</label>
                <.input
                  field={@reg_form[:password]}
                  type="password"
                  placeholder="••••••••"
                  class="auth-input"
                  required
                />
              </div>
              <button type="submit" class="btn-primary" phx-disable-with="Creating...">
                Create Account
              </button>
            </.form>

            <p class="switch-link mt-6 text-sm text-gray-600 flex justify-center">
              Already have an account?
              <.link patch={~p"/users/log-in"} class="font-bold hover:underline">Sign in</.link>
            </p>
          </div>
        </div>

    <!-- IMAGE PANEL -->
        <div class="image-panel">
          <img src="/images/image.png" />
          <div class="image-panel-overlay"></div>
          <div class="panel-copy">
            <%= if @live_action == :register do %>
              <p class="panel-eyebrow">Prodmast</p>
              <h2 class="panel-heading">New here?<br />Let's grow.</h2>
              <p class="panel-body">Create an account and unlock your full potential today.</p>
            <% else %>
              <p class="panel-eyebrow">Welcome Back</p>
              <h2 class="panel-heading">Good to<br />see you.</h2>
              <p class="panel-body">Sign in to continue your journey where you left off.</p>
            <% end %>
          </div>
        </div>
      </div>
    </div>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    
    if socket.assigns[:current_scope] && socket.assigns.current_scope.user do
      {:ok, redirect(socket, to: ~p"/")}
    else
      login_email = Phoenix.Flash.get(socket.assigns.flash, :email)
      login_form = to_form(%{"email" => login_email}, as: "user")
      reg_changeset = Accounts.change_user_email(%User{}, %{}, validate_unique: false)

      {:ok,
       socket
       |> assign(login_form: login_form, trigger_submit: false)
       |> assign(reg_form: to_form(reg_changeset, as: "user"))}
    end
  end

  @impl true
  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end

  # --- LOGIN HANDLERS ---
  @impl true
  def handle_event("submit_login", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end

  # --- REGISTRATION HANDLERS ---
  @impl true
  def handle_event("validate_register", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_email(%User{}, user_params, validate_unique: false)
    {:noreply, assign_reg_form(socket, Map.put(changeset, :action, :validate))}
  end

  def handle_event("save_register", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        {:ok, _} =
          Accounts.deliver_login_instructions(
            user,
            &url(~p"/users/log-in/#{&1}")
          )

        {:noreply,
         socket
         |> put_flash(:info, "Check your email to confirm your account.")
         |> push_navigate(to: ~p"/users/log-in")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_reg_form(socket, changeset)}
    end
  end

  defp assign_reg_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, reg_form: form)
  end
end
