module DemoSeed
  NAMES = %w[Demo-Dag Demo-Dina Demo-Doris Demo-Didrik SpådomsfullmektigFrøkenFramtiden].freeze

  def self.populate(host)
    Question.transaction do
      players = NAMES.map { |name| User.players.find_or_create_by!(nickname: name) }
      questions = [
        [ :open, "Blir det meldt om nordlys over Oslo før den siste trikken fra Jernbanetorget har kjørt hjem for kvelden?", 3 ],
        [ :locked, "Kom posten før lunsj?", 4 ],
        [ :resolved, "Tok takmåka heisen til tredje etasje?", 1 ],
        [ :cancelled, "Rakk orakelet siste buss?", 2 ]
      ]

      questions.each do |state, title, yes_count|
        source = "https://example.invalid/demo/#{state}"
        next if Question.exists?(author: host, source_url: source)

        question = Question.create!(
          author: host, title: "[Demo] #{title}", source_url: source, locks_at: 1.week.from_now,
          answer_options_attributes: [ { label: "Ja" }, { label: "Nei" } ]
        )
        yes, no = question.answer_options
        players.each_with_index do |player, index|
          question.picks.create!(user: player, answer_option: index < yes_count ? yes : no)
        end

        case state
        when :locked, :resolved
          # Backdate only after recording picks; normal validation requires a future deadline.
          question.update_column(:locks_at, 1.hour.ago)
          question.update!(result_option: yes) if state == :resolved
        when :cancelled
          question.update!(cancelled_at: Time.current, cancellation_reason: "Bussen ble innstilt.")
        end
      end
    end
  end
end
