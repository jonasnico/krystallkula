require_relative "../pilot_questions"
require_relative "../pilot_result_check"

namespace :pilot do
  desc "Legg inn de godkjente pilotspørsmålene som fortsatt er åpne"
  task :seed, [ :host_email ] => :environment do |_, args|
    hosts = User.hosts
    host = if args[:host_email].present?
      hosts.find_by(email_address: args[:host_email])
    elsif hosts.one?
      hosts.first
    end
    abort "Oppgi en ansatt: bin/rails 'pilot:seed[epost]'." unless host

    Question.transaction do
      PilotQuestions::ENTRIES.values.reverse_each do |entry|
        attributes = PilotQuestions.attributes(entry)
        title = attributes.fetch(:title)
        if Question.exists?(title: title)
          puts "Finnes allerede: #{title}"
        elsif attributes.fetch(:locks_at) <= Time.current
          puts "Fristen har gått ut: #{title}"
        else
          Question.create!(
            **attributes,
            author: host,
            answer_options_attributes: entry.fetch(:answers).map { |label| { label: label } }
          )
          puts "La inn: #{title}"
        end
      end

      Question.where(author: host, title: PilotQuestions::REPLACED_TITLES, archived_at: nil).find_each do |legacy|
        legacy.with_lock do
          next if legacy.archived_at?

          retirement = { archived_at: Time.current }
          unless legacy.resolved? || legacy.cancelled?
            retirement.merge!(cancelled_at: retirement.fetch(:archived_at), cancellation_reason: "Spørsmålet er erstattet i piloten.")
          end
          legacy.update!(retirement)
          puts "Tok ut av sentralen: #{legacy.title}"
        end
      end
    end
  end

  desc "Sjekk kildene til låste pilotspørsmål uten å publisere fasit"
  task check: :environment do
    failed = false
    PilotQuestions::ENTRIES.each do |key, entry|
      attributes = PilotQuestions.attributes(entry)
      question = Question.find_by(title: attributes.fetch(:title))
      next unless question&.locked? && !question.cancelled? && !question.resolved?

      unless attributes.all? { |name, value| question.public_send(name) == value } &&
          question.answer_options.pluck(:label) == entry.fetch(:answers)
        warn "#{question.title}: Spørsmålet er endret. Sjekk manuelt."
        next
      end

      result = PilotResultCheck.call(key, entry)
      if result
        label, evidence = result
        puts "#{question.title}: Forslag: #{label} (#{evidence})."
      else
        puts "#{question.title}: Sjekk manuelt i #{question.source_url}"
      end
    rescue PilotResultCheck::Pending => error
      puts "#{question.title}: Venter på fasit (#{error.message})."
    rescue PilotResultCheck::SourceError => error
      failed = true
      warn "#{question.title}: #{error.message}"
    end
    abort "Én eller flere kilder kunne ikke sjekkes." if failed
  end
end
