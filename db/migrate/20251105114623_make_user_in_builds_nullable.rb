# db/migrate/..._make_user_in_builds_nullable.rb

class MakeUserInBuildsNullable < ActiveRecord::Migration[7.1]
  def change
    # Дозволяємо полю user_id бути NULL
    change_column_null :builds, :user_id, true
  end
end
