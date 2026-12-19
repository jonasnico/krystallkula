require "test_helper"
require "rake"

class PilotSeedTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("pilot:seed")
    @task = Rake::Task["pilot:seed"]
    @host = users(:one)
  end

  test "loads all seven approved questions under the given host without duplicates" do
    travel_to Time.zone.local(2026, 12, 19) do
      assert_difference("Question.count", 7) { seed_pilot }
      assert_no_difference("Question.count") { seed_pilot }
    end

    blindern = Question.find_by!("title LIKE ?", "%Blindern%")
    assert_equal @host, blindern.author
    assert_equal Time.zone.local(2026, 12, 30, 23, 59), blindern.locks_at
    assert_match "31. desember", blindern.result_rule
    assert_equal [ "Minst 5 cm", "Under 5 cm" ], blindern.answer_options.pluck(:label)
    assert_equal 7, Question.where(author: @host).where.not(result_rule: nil).count
  end

  test "skips expired questions rather than changing their deadlines" do
    travel_to Time.zone.local(2026, 12, 27) do
      assert_difference("Question.count", 4) { seed_pilot }
    end

    assert_not Question.exists?([ "locks_at <= ?", Time.zone.local(2026, 12, 27) ])
  end

  test "reports a locked question awaiting its source without saving a result" do
    travel_to(Time.zone.local(2026, 12, 19)) do
      assert_difference("Question.count", 7) { seed_pilot }
    end
    task = Rake::Task["pilot:check"]
    task.reenable
    travel_to(Time.zone.local(2026, 12, 21, 7, 57)) do
      assert Question.find_by!(title: PilotQuestions::ENTRIES.fetch(:rent).fetch(:title)).locked?
      output, = capture_io { task.invoke }
      assert_includes output, "Venter på fasit"
      assert_not_includes output, "caps lock"
    ensure
      task.reenable
    end
    assert_not Question.where.not(result_option_id: nil).exists?
  end

  private
    def seed_pilot
      @task.reenable
      capture_io { @task.invoke(@host.email_address) }
    end
end
