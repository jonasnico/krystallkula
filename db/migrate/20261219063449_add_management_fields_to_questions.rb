class AddManagementFieldsToQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :questions, :cancelled_at, :datetime
    add_column :questions, :cancellation_reason, :string
    add_column :questions, :revision, :integer, default: 0, null: false
  end
end
