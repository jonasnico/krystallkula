require "test_helper"

class QuestionFlowTest < ActionDispatch::IntegrationTest
  setup do
    @author = users(:one)
    @player = users(:two)
    @locks_at = 1.week.from_now.change(sec: 0)
    @question = Question.create!(
      author: @author,
      title: "Hvilken dag blir varmest?",
      locks_at: @locks_at,
      source_url: "https://www.met.no/",
      answer_options_attributes: [ { label: "Lørdag" }, { label: "Søndag" } ]
    )
    @saturday, @sunday = @question.answer_options.to_a
  end

  test "questions are private" do
    get question_path(@question)

    assert_redirected_to new_session_path
  end

  test "a player can post a question with a deadline in Norwegian local time" do
    sign_in_as(@player)

    get new_question_path
    assert_response :success
    assert_select "input[name^='question[answer_options_attributes]']", count: 3

    assert_difference("Question.count", 1) do
      post questions_path, params: {
        question: {
          title: "Blir Noah mest populært?",
          source_url: "https://www.ssb.no/",
          locks_at: @locks_at.strftime("%Y-%m-%dT%H:%M"),
          answer_options_attributes: { "0" => { label: "Ja" }, "1" => { label: "Nei" }, "2" => { label: "" } }
        }
      }
    end

    question = Question.find_by!(title: "Blir Noah mest populært?")
    assert_redirected_to question_path(question)
    assert_equal @player, question.author
    assert_equal @locks_at, question.locks_at
    assert_equal [ "Ja", "Nei" ], question.answer_options.pluck(:label)
  end

  test "invalid sources and insufficient choices keep the question off the board" do
    sign_in_as(@player)

    assert_no_difference("Question.count") do
      post questions_path, params: {
        question: {
          title: "Ugyldig spørsmål",
          source_url: "javascript:alert(1)",
          locks_at: @locks_at,
          answer_options_attributes: { "0" => { label: "Ja" } }
        }
      }
    end

    assert_response :unprocessable_content
    assert_select "[role=alert] li", text: "Oppgi en gyldig kilde med https://."
    assert_select "[role=alert] li", text: "Legg inn minst to svaralternativer."
  end

  test "a player can revise one pick until the deadline, when the tally becomes visible" do
    @player.update!(nickname: "Kari")
    sign_in_as(@player)

    assert_difference("Pick.count", 1) do
      patch question_pick_path(@question), params: { pick: { answer_option_id: @saturday.id } }
    end
    assert_redirected_to question_path(@question)

    assert_no_difference("Pick.count") do
      patch question_pick_path(@question), params: { pick: { answer_option_id: @sunday.id } }
    end
    assert_equal @sunday, @question.picks.find_by!(user: @player).answer_option

    sign_in_as(@author)
    get question_path(@question)
    assert_select "#pick-tallies", count: 0
    assert_not_includes @response.body, "Kari"

    travel_to @locks_at do
      sign_in_as(@player)
      patch question_pick_path(@question), params: { pick: { answer_option_id: @saturday.id } }
      follow_redirect!

      assert_select "[role=alert]", text: "Fristen har gått ut."
      assert_select "#pick-tallies li", text: /Søndag: 1\s+\(Kari\)/
      assert_select "p", text: "Svarene er låst. Vi venter på fasiten."
      assert_equal @sunday, @question.picks.find_by!(user: @player).answer_option
    end
  end

  test "only the author can publish the result and only after the deadline" do
    sign_in_as(@author)
    post question_result_path(@question), params: { result: { answer_option_id: @saturday.id } }
    assert_nil @question.reload.result_option

    travel_to @locks_at do
      sign_in_as(@player)
      post question_result_path(@question), params: { result: { answer_option_id: @saturday.id } }
      assert_response :not_found
      assert_nil @question.reload.result_option

      sign_in_as(@author)
      post question_result_path(@question), params: { result: { answer_option_id: @saturday.id } }
      follow_redirect!
      assert_select "p", text: "Fasit: Lørdag"

      post question_result_path(@question), params: { result: { answer_option_id: @sunday.id } }
      assert_equal @saturday, @question.reload.result_option
    end
  end
end
