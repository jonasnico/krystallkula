namespace :pilot do
  desc "Legg inn pilotspørsmålene som fortsatt er åpne"
  task :seed, [ :host_email ] => :environment do |_, args|
    host = User.hosts.find_by(email_address: args[:host_email])
    abort "Opprett vertskontoen først. Bruk bin/rails 'pilot:seed[vertens e-post]'." unless host

    questions = [
      {
        title: "Måler Blindern minst 5 cm snø på bakken kl. 07.00 på julaften 2026?",
        locks_at: Time.zone.local(2026, 12, 24),
        source_url: "https://seklima.met.no/observations/",
        answers: %w[Ja Nei]
      },
      {
        title: "Hvor mange VM-gull tar Magnus Carlsen i hurtig- og lynsjakk i 2026?",
        locks_at: Time.zone.local(2026, 12, 26),
        source_url: "https://worldrapidandblitz.fide.com/",
        answers: %w[Ingen Ett To]
      },
      {
        title: "Hvilket navn står først på SSBs liste over guttenavn i 2026?",
        locks_at: Time.zone.local(2027, 1, 1),
        source_url: "https://www.ssb.no/befolkning/navn/statistikk/navn",
        answers: [ "Noah", "Jakob", "Et annet navn" ]
      }
    ]

    Question.transaction do
      questions.each do |entry|
        title = entry.fetch(:title)
        if Question.exists?(title: title)
          puts "Finnes allerede: #{title}"
        elsif entry.fetch(:locks_at) <= Time.current
          puts "Fristen har gått ut: #{title}"
        else
          Question.create!(
            **entry.except(:answers),
            author: host,
            answer_options_attributes: entry.fetch(:answers).map { |label| { label: label } }
          )
          puts "La inn: #{title}"
        end
      end
    end
  end
end
