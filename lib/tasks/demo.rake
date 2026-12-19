namespace :demo do
  desc "Legg inn fiktive spådommer i den lokale utviklingsdatabasen"
  task seed: :environment do
    abort "Demodata er kun for lokal utvikling." unless Rails.env.development? && ENV["FLY_APP_NAME"].blank?

    Rails.application.load_seed
    DemoSeed.populate(User.hosts.find_by!(email_address: "v@t.test"))
    puts "Demodata klare. Logg inn på kontor 101 med den lokale testkontoen."
  end
end
