defmodule MyApp.Repo.Migrations.AddPriorityToTodos do
  use Ecto.Migration

  def change do
    alter table :todos do
      add :priority, :integer, default: 0
    end

  end
end
