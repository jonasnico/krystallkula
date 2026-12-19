require "test_helper"
require "capybara/cuprite"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :cuprite, screen_size: [ 1280, 720 ], options: { process_timeout: 30 }

  private
    def assert_fits_viewport
      assert page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth"),
        "Horizontal overflow on #{page.evaluate_script('location.pathname')}"
    end
end
