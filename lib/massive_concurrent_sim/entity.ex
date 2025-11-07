defmodule MassiveConcurrentSim.Entity do
  use GenServer

  defstruct [:x, :y, alive?: false]

  def start_link(init_state) do
    GenServer.start_link(__MODULE__, init_state)
  end

  def get_state(pid), do: GenServer.call(pid, :get_state)

  @impl true
  def init(state), do: {:ok, struct(__MODULE__, state)}

  @impl true
  def handle_info({:update, new_alive}, state) do
    {:noreply, %{state | alive?: new_alive}}
  end

  @impl true
  def handle_info(_msg, state), do: {:noreply, state}

  @impl true
  def handle_call(:get_state, _from, state), do: {:reply, state, state}
end

