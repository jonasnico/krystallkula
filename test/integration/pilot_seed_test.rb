require "test_helper"
require "rake"

class PilotSeedTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("pilot:seed")
    @task = Rake::Task["pilot:seed"]
    @host = users(:one)
  end

  test "loads all nine approved questions under the given host without duplicates" do
    travel_to Time.zone.local(2026, 12, 19) do
      assert_difference("Question.count", 9) { seed_pilot }
      assert_no_difference("Question.count") { seed_pilot }
    end

    blindern = Question.find_by!("title LIKE ?", "%Blindern%")
    assert_equal @host, blindern.author
    assert_equal Time.zone.local(2026, 12, 30, 23, 59), blindern.locks_at
    assert_match "31. desember", blindern.result_rule
    assert_equal [ "Minst 5 cm", "Under 5 cm" ], blindern.answer_options.pluck(:label)
    assert_equal 9, Question.where(author: @host).where.not(result_rule: nil).count

    %i[times_square_dog bigfoot].each do |key|
      question = Question.find_by!(title: PilotQuestions::ENTRIES.fetch(key).fetch(:title))
      assert_equal Time.zone.local(2026, 12, 31, 23, 59), question.locks_at
      assert_equal %w[Ja Nei], question.answer_options.pluck(:label)
    end
  end

  test "updates an existing pilot title in place without changing votes or custom rules" do
    travel_to(Time.zone.local(2026, 12, 19)) do
      entry = PilotQuestions::ENTRIES.fetch(:times_square_dog)
      attrs = PilotQuestions.attributes(entry).merge(title: entry.fetch(:previous_title), author: @host)
      question = Question.create!(**attrs, answer_options_attributes: entry.fetch(:answers).map { |label| { label: label } })
      pick = question.picks.create!(user: users(:two), answer_option: question.answer_options.first)

      custom_entry = PilotQuestions::ENTRIES.fetch(:bigfoot)
      custom = Question.create!(
        **PilotQuestions.attributes(custom_entry).merge(title: custom_entry.fetch(:previous_title), author: @host, result_rule: "En annen regel."),
        answer_options_attributes: custom_entry.fetch(:answers).map { |label| { label: label } }
      )

      seed_pilot

      assert_equal entry.fetch(:title), question.reload.title
      assert_equal pick.answer_option_id, question.picks.sole.answer_option_id
      assert_equal custom_entry.fetch(:previous_title), custom.reload.title
      assert_not Question.exists?(title: custom_entry.fetch(:title))
    end
  end

  test "skips expired questions rather than changing their deadlines" do
    travel_to Time.zone.local(2026, 12, 27) do
      assert_difference("Question.count", 6) { seed_pilot }
    end

    assert_not Question.exists?([ "locks_at <= ?", Time.zone.local(2026, 12, 27) ])
  end

  test "retires the two legacy questions without deleting picks or changing Carlsen" do
    travel_to(Time.zone.local(2026, 12, 19)) do
      old = PilotQuestions::REPLACED_TITLES.map { |title| create_legacy_question(title) }
      carlsen = create_legacy_question("Hvor mange VM-gull tar Magnus Carlsen i hurtig- og lynsjakk i 2026?")
      pick = old.last.picks.create!(user: users(:two), answer_option: old.last.answer_options.first)

      seed_pilot
      old.each do |question|
        assert question.reload.cancelled?
        assert_equal Time.current, question.archived_at
      end
      assert_equal old.last.id, pick.reload.question_id
      assert_nil carlsen.reload.archived_at
      assert_not carlsen.cancelled?

      travel 1.hour
      assert_no_changes -> { old.last.reload.archived_at } do
        seed_pilot
      end
    end
  end

  test "reports a locked question awaiting its source without saving a result" do
    travel_to(Time.zone.local(2026, 12, 19)) do
      seed_pilot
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

    def create_legacy_question(title)
      Question.create!(title: title, author: @host, locks_at: 1.week.from_now,
        source_url: "https://example.com", answer_options_attributes: [ { label: "Ja" }, { label: "Nei" } ])
    end

    def seed_pilot
      @task.reenable
      capture_io { @task.invoke(@host.email_address) }
    end
end
