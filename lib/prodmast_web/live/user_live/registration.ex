defmodule ProdmastWeb.UserLive.Registration do
  use ProdmastWeb, :live_view

  alias Prodmast.Accounts
  alias Prodmast.Accounts.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="min-h-screen bg-[linear-gradient(135deg,#f5f9f6_60%,#d4edda_100%)] pt-24 pb-12 px-4">
        <div class="mx-auto max-w-[480px] bg-white rounded-[32px] shadow-xl shadow-brand-green/5 border border-brand-border p-8 md:p-12">
    <div class="text-center mb-10">
      <h1 class="text-3xl font-bold text-brand-dark mb-3">Create your account</h1>
      <p class="text-brand-muted">
        Join the future of manufacturing.
        <.link navigate={~p"/users/log-in"} class="text-brand-green-light font-semibold hover:underline decoration-2">
          Log in
        </.link>
      </p>
    </div>

       <.form for={@form} id="registration_form" phx-submit="save" phx-change="validate" class="space-y-6">
      <%!-- 1. ADD THE NAME INPUT --%>
      <div class="space-y-2">
        <.input
          field={@form[:full_name]}
          type="text"
          label="Name"
          placeholder="your name"
          required
        />
      </div>

      <div class="space-y-2">
        <.input
          field={@form[:email]}
          type="email"
          label="Email"
          placeholder="your email"
          required
        />
      </div>

      <%!-- 2. ADD PASSWORD & CONFIRMATION --%>
      <div class="space-y-2">
        <.input
          field={@form[:password]}
          type="password"
          label="Password"
          required
        />
      </div>

      <div class="space-y-2">
        <.input
          field={@form[:password_confirmation]}
          type="password"
          label="Confirm Password"
          required
        />
      </div>

      <.button phx-disable-with="Creating account..." class="btn-primary w-full py-4 text-lg">
        Get Started <span class="ml-2">→</span>
      </.button>
    </.form>


    <p class="mt-8 text-center text-xs text-brand-muted px-6">
      By signing up, you agree to our
      <a href="#" class="underline">Terms</a> and
      <a href="#" class="underline">Privacy Policy</a>.
    </p>
    </div>
    </div>

    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket)
      when not is_nil(user) do
    {:ok, redirect(socket, to: ProdmastWeb.UserAuth.signed_in_path(socket))}
  end

  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_email(%User{}, %{}, validate_unique: false)

    {:ok, assign_form(socket, changeset), temporary_assigns: [form: nil]}
  end

  @impl true
  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        {:ok, _} =
          Accounts.deliver_login_instructions(
            user,
            &url(~p"/users/log-in/#{&1}")
          )

        {:noreply,
         socket
         |> put_flash(
           :info,
           "An email was sent to #{user.email}, please access it to confirm your account."
         )
         |> push_navigate(to: ~p"/users/log-in")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_email(%User{}, user_params, validate_unique: false)
    {:noreply, assign_form(socket, Map.put(changeset, :action, :validate))}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, form: form)
  end
end
