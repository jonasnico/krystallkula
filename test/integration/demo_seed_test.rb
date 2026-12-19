require "test_helper"
require "rake"

class DemoSeedTest < ActiveSupport::TestCase
  test "the task refuses to populate a non-development database" do
    Rails.application.load_tasks unless Rake::Task.task_defined?("demo:seed")
    assert_no_difference [ "Question.count", "User.count" ] do
      capture_io { assert_raises(SystemExit) { Rake::Task["demo:seed"].invoke } }
    end
  end

  test "all four states are available and reruns preserve existing predictions" do
    host = users(:one)
    DemoSeed.populate(host)
    questions = Question.where(author: host)
    assert_equal 4, questions.size
    assert_equal 1, questions.count { |q| q.answer_unavailable_reason.nil? }
    assert_equal 1, questions.count { |q| q.locked? && !q.resolved? }
    assert_equal 1, questions.count(&:cancelled?)
    resolved = questions.find(&:resolved?)
    assert_equal 5, resolved.picks.count
    assert_equal 1, resolved.picks.where(answer_option: resolved.result_option).count

    assert_no_difference [ "Question.count", "User.count", "AnswerOption.count", "Pick.count" ] do
      DemoSeed.populate(host)
    end
  end
end
