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
          result_rule: "Bruk førsteplassen på SSBs liste.",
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
    follow_redirect!
    assert_select ".glass h2", text: "Slik avgjøres det"
    assert_select ".glass p", text: "Bruk førsteplassen på SSBs liste."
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
      submit_pick(@saturday)
    end
    assert_redirected_to question_path(@question)

    assert_no_difference("Pick.count") do
      submit_pick(@sunday)
    end
    assert_equal @sunday, @question.picks.find_by!(user: @player).answer_option

    sign_in_as(@author)
    get question_path(@question)
    assert_select "#pick-tallies", count: 0
    assert_not_includes @response.body, "Kari"

    travel_to @locks_at do
      sign_in_as(@player)
      submit_pick(@saturday)
      follow_redirect!

      assert_select "[role=alert]", text: "Fristen har gått ut."
      assert_select "#pick-tallies li", text: /Søndag\s+1 av 1\s+Kari/
      assert_select ".glass p", text: "Spådommene er låst. Venter på fasit."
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
      assert_select "p", text: "Du spådde ikke denne gangen."
      assert_select ".winner meter[aria-label='Lørdag'][value='0']"

      post question_result_path(@question), params: { result: { answer_option_id: @sunday.id } }
      assert_equal @saturday, @question.reload.result_option

      cancel_question("For sent")
      assert_not @question.reload.cancelled?
      assert_equal @saturday, @question.result_option
    end
  end

  test "the verdict reflects the signed-in player's pick, not the most recent pick" do
    sign_in_as(@player)
    submit_pick(@saturday)
    sign_in_as(@author)
    submit_pick(@sunday)

    travel_to @locks_at do
      post question_result_path(@question), params: { result: { answer_option_id: @saturday.id } }
      follow_redirect!
      assert_select "p", text: /Bom\./
      assert_select ".winner meter[value='1'][max='2']"

      sign_in_as(@player)
      get question_path(@question)
      assert_select "p", text: /Fulltreffer!/
    end
  end

  test "a host can edit options before the first answer and outdated answer forms are rejected" do
    sign_in_as(@player)
    get question_path(@question)
    assert_select "input[name='pick[question_revision]'][value='0']"

    sign_in_as(@author)
    get edit_question_path(@question)
    assert_response :success
    assert_select "input[value='Lørdag']"

    patch question_path(@question), params: { question: { answer_options_attributes: {
      "0" => { id: @saturday.id, label: "Fredag" },
      "2" => { label: "Mandag" }
    } } }
    assert_redirected_to question_path(@question)
    assert_equal [ "Fredag", "Søndag", "Mandag" ], @question.reload.answer_options.pluck(:label)

    sign_in_as(@player)
    assert_no_difference("Pick.count") { submit_pick(@saturday, revision: 0) }
    follow_redirect!
    assert_select "[role=alert]", text: "Spørsmålet er endret. Les det på nytt før du svarer."

    sign_in_as(@author)
    get edit_question_path(@question)
    assert_select "input[type='checkbox'][name$='[_destroy]']"

    patch question_path(@question), params: { question: {
      title: "Hvilken dag kommer sola?",
      answer_options_attributes: { "2" => { id: @question.answer_options.last.id, _destroy: "1" } }
    } }
    assert_redirected_to question_path(@question)
    assert_equal [ "Fredag", "Søndag" ], @question.reload.answer_options.pluck(:label)
    assert_equal "Hvilken dag kommer sola?", @question.title

    sign_in_as(@player)
    assert_difference("Pick.count", 1) { submit_pick(@saturday) }
  end

  test "a host can permanently delete an unanswered question after confirmation" do
    sign_in_as(@author)

    get question_path(@question)
    assert_select "a[href='#{confirm_deletion_question_path(@question)}']", text: "Slett spørsmål …"
    assert_no_difference("Question.count") { get confirm_deletion_question_path(@question) }
    assert_response :success

    assert_difference("Question.count", -1) do
      assert_difference("AnswerOption.count", -2) { delete question_path(@question) }
    end
    assert_redirected_to spaatelefonen_path
  end

  test "a player cannot manage questions even when they authored one" do
    player = User.create!(nickname: "Kari")
    @question.update!(author: player)
    sign_in_as(player)

    get question_path(@question)
    assert_select "a[href='#{edit_question_path(@question)}']", count: 0
    get edit_question_path(@question)
    assert_response :forbidden
    patch question_path(@question), params: { question: { title: "Endret" } }
    assert_response :forbidden
    delete question_path(@question)
    assert_response :forbidden
    cancel_question("Endret")
    assert_response :forbidden
    assert_equal "Hvilken dag blir varmest?", @question.reload.title
  end

  test "after the first answer the host can only cancel with a reason and saved answers stay private until the deadline" do
    @player.update!(nickname: "Kari")
    sign_in_as(@player)
    submit_pick(@sunday)

    sign_in_as(@author)
    patch question_path(@question), params: { question: { title: "Endret" } }
    assert_redirected_to question_path(@question)
    assert_equal "Hvilken dag blir varmest?", @question.reload.title
    assert_no_difference("Question.count") { delete question_path(@question) }
    assert_redirected_to question_path(@question)

    get new_question_cancellation_path(@question)
    assert_response :success
    cancel_question("   ")
    assert_response :unprocessable_content
    assert_select "[role=alert]", text: "Skriv hvorfor du avlyser spørsmålet."
    assert_not @question.reload.cancelled?

    assert_no_difference("Pick.count") { cancel_question("Kilden er trukket.") }
    follow_redirect!
    assert_select "p", text: "Avlyst: Kilden er trukket."
    assert_select "#pick-tallies", count: 0

    get spaatelefonen_path
    assert_select ".questions li span", text: "Brutt forbindelse · Avlyst"

    sign_in_as(@player)
    submit_pick(@saturday)
    follow_redirect!
    assert_select "[role=alert]", text: "Spørsmålet er avlyst."
    assert_select "p", text: "Din spådom: Søndag"
    assert_equal @sunday, @question.picks.sole.answer_option

    travel_to @locks_at do
      sign_in_as(@author)
      post question_result_path(@question), params: { result: { answer_option_id: @saturday.id } }
      follow_redirect!
      assert_select "[role=alert]", text: "Spørsmålet er avlyst."
      assert_select "#pick-tallies li", text: /Søndag\s+1 av 1\s+Kari/
      assert_nil @question.reload.result_option
    end
  end

  test "an unanswered question can no longer be changed or deleted once the deadline passes" do
    sign_in_as(@author)
    travel_to @locks_at do
      get question_path(@question)
      assert_select "a[href='#{new_question_cancellation_path(@question)}']", text: "Avlys spørsmål …"
      assert_select "a[href='#{confirm_deletion_question_path(@question)}']", count: 0

      patch question_path(@question), params: { question: { locks_at: 1.day.from_now } }
      assert_equal @locks_at, @question.reload.locks_at
      assert_no_difference("Question.count") { delete question_path(@question) }
      assert_redirected_to question_path(@question)
      cancel_question("Ingen svarte.")
      assert @question.reload.cancelled?
    end
  end

  private
    def submit_pick(option, revision: @question.reload.revision)
      patch question_pick_path(@question), params: { pick: { answer_option_id: option.id, question_revision: revision } }
    end

    def cancel_question(reason)
      post question_cancellation_path(@question), params: { question: { cancellation_reason: reason } }
    end
end
