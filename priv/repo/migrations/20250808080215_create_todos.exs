defmodule MyApp.Repo.Migrations.CreateTodos do
  use Ecto.Migration

  def change do
    create table(:todos) do
      add :title, :string
      add :done, :boolean, default: false, null: false
      add :description, :text
      add :due_date, :date
      add :priority, :integer, default: 0, null: false

      timestamps(type: :utc_datetime)
    end
  end
end
