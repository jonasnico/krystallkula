require "test_helper"
require "rake"

class PilotSeedTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("pilot:seed")
    @task = Rake::Task["pilot:seed"]
    @host = users(:one)
  end

  test "loads all three sourced questions under the given host without duplicates" do
    travel_to Time.zone.local(2026, 12, 19) do
      assert_difference("Question.count", 3) { seed_pilot }
      assert_no_difference("Question.count") { seed_pilot }
    end

    blindern = Question.find_by!("title LIKE ?", "%Blindern%")
    assert_equal @host, blindern.author
    assert_equal Time.zone.local(2026, 12, 24), blindern.locks_at
    assert_equal "https://seklima.met.no/observations/", blindern.source_url
    assert_equal [ "Ja", "Nei" ], blindern.answer_options.pluck(:label)
  end

  test "skips expired questions rather than changing their deadlines" do
    travel_to Time.zone.local(2026, 12, 27) do
      assert_difference("Question.count", 1) { seed_pilot }
    end

    assert_equal "https://www.ssb.no/befolkning/navn/statistikk/navn", Question.sole.source_url
  end

  private
    def seed_pilot
      @task.reenable
      capture_io { @task.invoke(@host.email_address) }
    end
end
