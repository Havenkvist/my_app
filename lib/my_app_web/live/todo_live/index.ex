defmodule MyAppWeb.TodoLive.Index do
  use MyAppWeb, :live_view

  alias MyApp.Todos

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="toolbar flex justify-between mb-4">
        <.header>
          {@page_title}
        </.header>

        <form phx-change="search">
          <input
            type="text"
            name="q"
            value={@q || ""}
            placeholder="Search todos..."
            class="border border-gray-300 rounded px-2 py-1 focus:border-blue-400 focus:ring focus:ring-blue-200 focus:ring-opacity-50"
          />
        </form>

        <.button variant="primary" navigate={~p"/todos/new"}>
          <.icon name="hero-plus" /> New Todo
        </.button>
      </div>

      <.table
        id="todos"
        rows={@streams.todos}
        row_click={fn {_id, todo} -> JS.navigate(~p"/todos/#{todo}") end}
      >
        <:col phx-change="updateTitle" :let={{_id, todo}} label="Title">
          {todo.title}
        </:col>

        <:col :let={{_id, todo}}
          label={~H'''
            <a href="#" phx-click="sort" phx-value-by="done">Done</a>
          '''}>
          {todo.done}
        </:col>

        <:col phx-change="updateDescription" :let={{_id, todo}} label="Description">
          {todo.description}
        </:col>

        <:col :let={{_id, todo}} label="Due Date">
          {todo.due_date}
        </:col>

        <:col :let={{_id, todo}}
          label={~H'''
            <a href="#" phx-click="sort" phx-value-by="priority">Priority</a>
          '''}>
          {todo.priority}
        </:col>

        <:action :let={{_id, todo}}>
          <div class="sr-only">
            <.link navigate={~p"/todos/#{todo}"}>Show</.link>
          </div>
          <.link navigate={~p"/todos/#{todo}/edit"}>Edit</.link>
        </:action>

        <:action :let={{id, todo}}>
          <.link
            phx-click={JS.push("delete", value: %{id: todo.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "Listing Todos")
      |> assign(:sort_by, :priority)
      |> assign(:sort_order, :desc)
      |> assign(:q, "") # ensures @q exists so search bar works
      |> stream(:todos, Todos.list_todos())

    {:ok, socket}
  end

  @impl true
  def handle_event("sort", %{"by" => by}, socket) do
    by_atom = String.to_existing_atom(by)

    new_order =
      if socket.assigns.sort_by == by_atom and socket.assigns.sort_order == :desc do
        :asc
      else
        :desc
      end

    todos =
      Todos.list_todos()
      |> Enum.sort_by(&Map.get(&1, by_atom), sort_direction(new_order))

    {:noreply,
     socket
     |> assign(:sort_by, by_atom)
     |> assign(:sort_order, new_order)
     |> stream(:todos, todos, reset: true)}
  end

  defp sort_direction(:asc), do: :asc
  defp sort_direction(:desc), do: :desc

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    todo = Todos.get_todo!(id)
    {:ok, _} = Todos.delete_todo(todo)

    socket = put_flash(socket, :info, "Post deleted successfully")

    {:noreply, stream_delete(socket, :todos, todo)}
  end

  @impl true
  def handle_event("search", %{"q" => query}, socket) do
    todos =
      Todos.list_todos()
      |> Enum.filter(fn todo ->
        String.contains?(String.downcase(todo.title), String.downcase(query)) or
        String.contains?(String.downcase(todo.description), String.downcase(query)) or
        String.contains?(String.downcase(to_string(todo.done)), String.downcase(query))
      end)

    {:noreply,
     socket
     |> assign(:q, query)
     |> stream(:todos, todos, reset: true)}
  end

  @impl true
  def handle_event("updateDescription", %{"q" => query}, socket) do
    todos =
      Todos.list_todos()
      |> Enum.map(fn todo ->
        if String.contains?(String.downcase(todo.description), String.downcase(query)) do
          %{todo | description: query}
        else
          todo
        end
      end)

    {:noreply,
     socket
     |> stream(:todos, todos, reset: true)}
  end

  @impl true
  def handle_event("updateTitle", %{"q" => query}, socket) do
    todos =
      Todos.list_todos()
      |> Enum.map(fn todo ->
        if String.contains?(String.downcase(todo.title), String.downcase(query)) do
          %{todo | title: query}
        else
          todo
        end
      end)

    {:noreply,
     socket
     |> stream(:todos, todos, reset: true)}
  end
end
