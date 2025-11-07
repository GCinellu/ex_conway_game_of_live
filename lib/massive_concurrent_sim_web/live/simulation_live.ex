defmodule MassiveConcurrentSimWeb.SimulationLive do
  use Phoenix.LiveView
  alias MassiveConcurrentSim.World

  @refresh_interval 400

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: schedule_refresh()
    {:ok, assign(socket, tick: 0, entities: [])}
  end

  @impl true
  def handle_info(:refresh, socket) do
    entities = World.get_entities()
    schedule_refresh()

    {:noreply, assign(socket, entities: entities, tick: socket.assigns.tick + 1)}
  end

  defp schedule_refresh, do: Process.send_after(self(), :refresh, @refresh_interval)

  @impl true
  def render(assigns) do
    
    ~H"""
    <div class="p-4">
      <h1 class="text-xl font-bold mb-2">Massive Concurrent Simulation</h1>
      <p class="mb-4">Tick: <%= @tick %> | Entities: <%= length(@entities) %></p>

      <div class="grid gap-[1px] bg-gray-300"
           style="grid-template-columns: repeat(50, 10px); width: fit-content;">
        <%= for y <- 1..50, x <- 1..50 do %>
          <% active =
            Enum.any?(@entities, fn e ->
              e.x == x and e.y == y and Map.get(e, :alive?, true)
            end) %>
          <div class={"w-[10px] h-[10px] #{if active, do: "bg-green-500", else: "bg-gray-100"}"}></div>
        <% end %>
      </div>
    </div>
    """
  end
end
