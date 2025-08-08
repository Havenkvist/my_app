defmodule MyApp.Repo.Migrations.AddDuedateToTodos do
  use Ecto.Migration

  def change do
    alter table(:todos) do
      add :due_date, :date
    end

    create index(:todos, [:due_date])

  end
end
