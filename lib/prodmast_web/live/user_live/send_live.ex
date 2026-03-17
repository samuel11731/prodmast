defmodule ProdmastWeb.UserLive.SendLive do
  use ProdmastWeb, :live_view

  @layout false

  @rates %{"KES" => 1.0, "USD" => 0.00775, "EUR" => 0.00714, "GBP" => 0.00611, "UGX" => 28.5}
  @wire_fee 452.0
  @pct_fee 0.0032

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Send Money")
     |> assign(:amount, "5000")
     |> assign(:send_currency, "EUR")
     |> assign(:receive_currency, "USD")
     |> assign(:step, 1)
     |> assign(:recipient_name, "")
     |> assign(:recipient_bank, "")
     |> assign(:recipient_account, "")
     |> compute()}
  end

  @impl true
  def handle_params(_params, _uri, socket), do: {:noreply, socket}

  @impl true
  def handle_event("next_step", _params, socket) do
    {:noreply, assign(socket, :step, min(socket.assigns.step + 1, 4))}
  end

  @impl true
  def handle_event("prev_step", _params, socket) do
    {:noreply, assign(socket, :step, max(socket.assigns.step - 1, 1))}
  end

  @impl true
  def handle_event("update_recipient", params, socket) do
    {:noreply,
     socket
     |> assign(:recipient_name, Map.get(params, "recipient_name", socket.assigns.recipient_name))
     |> assign(:recipient_bank, Map.get(params, "recipient_bank", socket.assigns.recipient_bank))
     |> assign(
       :recipient_account,
       Map.get(params, "recipient_account", socket.assigns.recipient_account)
     )}
  end

  # Handles changes from the main form
  @impl true
  def handle_event("update_amounts", params, socket) do
    amount = Map.get(params, "amount", socket.assigns.amount)
    send_curr = Map.get(params, "send_currency", socket.assigns.send_currency)
    receive_curr = Map.get(params, "receive_currency", socket.assigns.receive_currency)

    {:noreply,
     socket
     |> assign(:amount, amount)
     |> assign(:send_currency, send_curr)
     |> assign(:receive_currency, receive_curr)
     |> compute()}
  end

  defp compute(socket) do
    raw = socket.assigns.amount |> String.replace(",", "") |> Float.parse()

    amt =
      case raw do
        {v, _} -> v
        _ -> 0.0
      end

    sr = Map.get(@rates, socket.assigns.send_currency, 1.0)
    rr = Map.get(@rates, socket.assigns.receive_currency, 1.0)

    amt_kes = amt / sr
    wire = @wire_fee
    pct = amt_kes * @pct_fee
    total_fees = wire + pct
    net_kes = max(amt_kes - total_fees, 0.0)
    gets = net_kes * rr
    rate = rr / sr

    socket
    |> assign(:wire_fee_disp, Float.round(wire * sr, 2))
    |> assign(:pct_fee_disp, Float.round(pct * sr, 2))
    |> assign(:total_fees_disp, Float.round(total_fees * sr, 2))
    |> assign(:net_disp, Float.round(net_kes * sr, 2))
    |> assign(:recipient_gets, Float.round(gets, 2))
    |> assign(:exchange_rate, Float.round(rate, 6))
  end

  defp currencies, do: ["KES", "USD", "EUR", "GBP", "UGX"]
  defp symbol("USD"), do: "$"
  defp symbol("EUR"), do: "€"
  defp symbol("GBP"), do: "£"
  defp symbol("KES"), do: "KSh"
  defp symbol("UGX"), do: "USh"
  defp symbol(_), do: ""
  defp fmt(v), do: :erlang.float_to_binary(v, decimals: 2)
end
