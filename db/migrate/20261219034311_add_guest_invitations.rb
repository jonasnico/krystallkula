class AddGuestInvitations < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :email_address, true
    change_column_null :users, :password_digest, true
    add_check_constraint :users, "(email_address IS NULL) = (password_digest IS NULL)", name: "users_credentials_pair"
    add_column :users, :nickname, :string
    add_column :users, :nickname_key, :string
    add_index :users, :nickname_key, unique: true

    create_table :invitations do |t|
      t.references :user, foreign_key: true
      t.datetime :expires_at, null: false
      t.datetime :revoked_at
      t.datetime :used_at

      t.timestamps
    end
  end
end
