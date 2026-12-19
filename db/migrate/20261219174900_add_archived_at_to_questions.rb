class AddArchivedAtToQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :questions, :archived_at, :datetime
  end
end
