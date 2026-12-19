if Rails.env.development? && ENV["FLY_APP_NAME"].blank?
  User.find_or_create_by!(email_address: "v@t.test") do |user|
    user.password = "vert"
  end
end
