class AddOwnerToTasks < ActiveRecord::Migration[8.1]
  def up
    # Only development data exists, so existing tasks are not given an owner.
    if select_value("SELECT EXISTS (SELECT 1 FROM tasks)")
      raise ActiveRecord::MigrationError,
            "tasks must be empty to add a required owner. Recreate the development database with `bin/rails db:reset`."
    end

    add_reference :tasks, :owner, type: :uuid, null: false, index: true, foreign_key: { to_table: :users }
  end

  def down
    remove_reference :tasks, :owner, foreign_key: { to_table: :users }
  end
end
