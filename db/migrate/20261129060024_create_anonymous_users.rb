class CreateAnonymousUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :anonymous_users do |t|
      t.string :token_digest, null: false
      t.timestamps
    end
    add_index :anonymous_users, :token_digest, unique: true
    add_check_constraint :anonymous_users, "token_digest <> ''", name: :token_check
  end
end
