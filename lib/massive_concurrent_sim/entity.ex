defmodule MassiveConcurrentSim.Entity do
  use GenServer

  defstruct [:id, :x, :y, :energy, :age, alive?: true]

  def start_link(init_state) do
    GenServer.start_link(__MODULE__, init_state)
  end

  @impl true
  def init(state) do
    {:ok, state}
  end

  @impl true
  def handle_info(:tick, %{alive?: true} = state) do
    new_state = 
      state
      |> consume_energy()
      |> maybe_move()
      |> increment_age()

    {:noreply, new_state}
  end

  def handle_info(:tick, state), do: {:noreply, state}

  defp consume_energy(state), do: %{state | energy: state.energy - 1}
  defp increment_age(state), do: %{state | age: state.age + 1}

  defp maybe_move(%{x: x, y: y} = s) do
    dx = Enum.random(-1..1)
    dy = Enum.random(-1..1)
    %{s | x: x + dx, y: y + dy}
  end

  def get_state(pid), do: GenServer.call(pid, :get_state)


  @impl true
  def handle_call(:get_state, _from, state), do: {:reply, state, state}
end
