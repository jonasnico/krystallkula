module ApplicationHelper
  def oslo_time_tag(time)
    time_tag time, format: "%d.%m.%Y kl. %H:%M"
  end
end
