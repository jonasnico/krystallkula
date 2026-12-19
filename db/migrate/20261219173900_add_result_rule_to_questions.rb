class AddResultRuleToQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :questions, :result_rule, :text
  end
end
