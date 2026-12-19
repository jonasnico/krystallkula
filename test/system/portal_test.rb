require "application_system_test_case"

class PortalSystemTest < ApplicationSystemTestCase
  test "the directory sits beside the building on desktop and below it on mobile" do
    visit root_path
    assert_selector "#lift"

    [ 1280, 928, 320 ].each do |width|
      page.current_window.resize_to(width, 720)
      assert_equal width, page.evaluate_script("window.innerWidth")
      assert_fits_viewport
      house = find(".house").evaluate_script("this.getBoundingClientRect().toJSON()")
      board = find(".board").evaluate_script("this.getBoundingClientRect().toJSON()")

      if width == 320
        assert_operator board["top"], :>=, house["bottom"]
      else
        assert_operator board["left"], :>=, house["right"]
        assert_operator board["top"], :<, house["bottom"]
      end
    end
  end

  test "a player can join, save a prediction and return to a working portal" do
    invitation = Invitation.create!(expires_at: 1.day.from_now)
    question = Question.create!(
      author: users(:one), title: "Blir det snø på Blindern på julaften?",
      locks_at: 1.day.from_now, source_url: "https://seklima.met.no/",
      result_rule: "Bruk snødybden målt på Blindern. Nøyaktig 5 cm teller som ja. Mangler målingen, venter vi på fasit.",
      answer_options_attributes: [ { label: "Ja" }, { label: "Nei" } ]
    )
    archived = Question.create!(
      author: users(:one), title: "Det gamle snøspørsmålet",
      locks_at: 1.day.from_now, source_url: "https://seklima.met.no/",
      archived_at: Time.current, cancelled_at: Time.current, cancellation_reason: "Spørsmålet er erstattet i piloten.",
      answer_options_attributes: [ { label: "Ja" }, { label: "Nei" } ]
    )

    page.current_window.resize_to(320, 800)
    visit invitation_path(token: invitation.token)
    fill_in "Spånavn", with: "Spå" + "a" * 29
    assert_fits_viewport
    click_button "Sett meg over"
    assert_current_path spaatelefonen_path
    [ 320, 928, 1280 ].each do |width|
      page.current_window.resize_to(width, 800)
      assert_link question.title
      assert_no_link archived.title
      assert_fits_viewport
    end
    visit question_path(archived)
    assert_text archived.cancellation_reason
    visit spaatelefonen_path
    click_link question.title
    [ 320, 928, 1280 ].each do |width|
      page.current_window.resize_to(width, 800)
      assert_selector ".glass", text: question.result_rule
      assert_link "Alle spådommer", href: spaatelefonen_path
      assert_fits_viewport
    end
    page.current_window.resize_to(320, 800)
    choose "Ja"
    recordings = 4.times.map do
      click_button "Spåtelefonen"
      recording = find("#oracle p", text: /Opptak fra/).text
      click_button "Legg på"
      recording
    end
    assert_equal 4, recordings.uniq.size
    click_button "Spåtelefonen"
    assert_selector "#oracle p", exact_text: recordings.first
    click_button "Legg på"
    assert_checked_field "Ja"
    assert_fits_viewport
    click_button "Avgi spådom"
    assert_selector "[role=status]", text: "Du spådde: Ja."
    assert_checked_field "Ja"
    assert_fits_viewport

    click_link "Alle spådommer"
    assert_current_path spaatelefonen_path
    click_link "Til Krystallkula"
    assert_current_path root_path
    find("#lift").click
    assert_text "Heisen · 2. etasje"
    within(".board") { click_link "Spådomsetaten" }
    click_link question.title
    assert_checked_field "Ja"
  end
end
