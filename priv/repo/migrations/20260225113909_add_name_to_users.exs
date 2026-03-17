defmodule Prodmast.Repo.Migrations.AddNameToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :full_name, :string, null: false
    end

    create unique_index(:users, [:full_name])
  end
end
