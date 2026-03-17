defmodule ProdmastWeb.DashboardLive do
  use ProdmastWeb, :live_view

  @layout false

  @all_orders [
    %{
      id: "ORD-001",
      client: "Acme Corp",
      method: "Credit Card",
      num: 500,
      qty: 500,
      status: :completed,
      date: "Mar 1, 2026"
    },
    %{
      id: "ORD-002",
      client: "BuildRight Ltd",
      method: "M-Pesa",
      num: 200,
      qty: 200,
      status: :in_progress,
      date: "Mar 2, 2026"
    },
    %{
      id: "ORD-003",
      client: "TechMake Inc",
      method: "Bank Transfer",
      num: 1200,
      qty: 1200,
      status: :pending,
      date: "Mar 2, 2026"
    },
    %{
      id: "ORD-004",
      client: "UrbanBuild Co",
      method: "Bank Transfer",
      num: 800,
      qty: 800,
      status: :completed,
      date: "Mar 1, 2026"
    },
    %{
      id: "ORD-005",
      client: "NovaTech",
      method: "Credit Card",
      num: 60,
      qty: 60,
      status: :cancelled,
      date: "Feb 28, 2026"
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Dashboard")
     |> assign(:active_tab, :dashboard)
     |> assign(:pro_mode, false)
     |> assign(:search_query, "")
     |> assign(:filter_status, "all")
     |> assign(:sort_by, "date_desc")
     |> assign(:filtered_orders, @all_orders)
     |> assign(:stats, %{
       total_projects: 1_951,
       active_orders: 87,
       clients: 100,
       revenue: "ksh 4.2M"
     })}
  end

  @impl true
  def handle_params(_params, _uri, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_pro_mode", _params, socket) do
    {:noreply, assign(socket, :pro_mode, !socket.assigns.pro_mode)}
  end

  @impl true
  def handle_event("search", %{"query" => query}, socket) do
    socket = assign(socket, search_query: query)
    {:noreply, assign(socket, filtered_orders: filter_and_sort_orders(socket.assigns))}
  end

  @impl true
  def handle_event("filter", %{"status" => status}, socket) do
    socket = assign(socket, filter_status: status)
    {:noreply, assign(socket, filtered_orders: filter_and_sort_orders(socket.assigns))}
  end

  @impl true
  def handle_event("sort", %{"by" => by}, socket) do
    socket = assign(socket, sort_by: by)
    {:noreply, assign(socket, filtered_orders: filter_and_sort_orders(socket.assigns))}
  end

  defp filter_and_sort_orders(assigns) do
    query = String.downcase(assigns.search_query)
    status = assigns.filter_status

    @all_orders
    |> Enum.filter(fn order ->
      matches_search? =
        query == "" or
          String.contains?(String.downcase(order.id), query) or
          String.contains?(String.downcase(order.client), query) or
          String.contains?(String.downcase(order.method), query)

      matches_status? =
        status == "all" or Atom.to_string(order.status) == status

      matches_search? and matches_status?
    end)
    |> Enum.sort_by(
      fn order ->
        case assigns.sort_by do
          "qty_asc" -> order.qty
          "qty_desc" -> order.qty
          "date_asc" -> order.date
          "date_desc" -> order.date
          _ -> order.date
        end
      end,
      fn a, b ->
        case assigns.sort_by do
          "qty_asc" -> a <= b
          "qty_desc" -> a >= b
          "date_asc" -> Date.from_iso8601!(parse_date(a)) <= Date.from_iso8601!(parse_date(b))
          "date_desc" -> Date.from_iso8601!(parse_date(a)) >= Date.from_iso8601!(parse_date(b))
          _ -> true
        end
      end
    )
  end

  defp parse_date(date_str) do
    parts = String.split(String.replace(date_str, ",", ""), " ")
    month_name = Enum.at(parts, 0)
    day = Enum.at(parts, 1) |> String.pad_leading(2, "0")
    year = Enum.at(parts, 2)

    month_num =
      case month_name do
        "Jan" -> "01"
        "Feb" -> "02"
        "Mar" -> "03"
        "Apr" -> "04"
        "May" -> "05"
        "Jun" -> "06"
        "Jul" -> "07"
        "Aug" -> "08"
        "Sep" -> "09"
        "Oct" -> "10"
        "Nov" -> "11"
        "Dec" -> "12"
        _ -> "01"
      end

    "#{year}-#{month_num}-#{day}"
  end
end
