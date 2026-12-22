require 'capybara/rspec'
require 'selenium-webdriver'

module ChromeResetWithoutWildcard
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    types = params[:storageTypes].to_s.split(",")
    super("Network.clearBrowserCookies") if types.delete("cookies")

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin, storageTypes: types.join(","))) if origin && types.any?
  end
end

if Gem.loaded_specs.fetch("capybara").version == Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcard)
end

if ENV['CI']

  Capybara.register_driver :remote_chrome do |app|
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument('--no-sandbox')
    options.add_argument('--headless')
    options.add_argument('--disable-gpu')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--window-size=1680,1050')

    Capybara::Selenium::Driver.new(
      app,
      browser: :chrome,
      options: options
    )
  end
else

  Capybara.register_driver :remote_chrome do |app|
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument('no-sandbox')
    options.add_argument('headless')
    options.add_argument('disable-gpu')
    options.add_argument('window-size=1680,1050')

    Capybara::Selenium::Driver.new(
      app,
      browser: :remote,
      url: ENV.fetch('SELENIUM_DRIVER_URL', 'http://chrome:4444/wd/hub'),
      capabilities: options
    )
  end
end

Capybara.default_driver = :remote_chrome
Capybara.javascript_driver = :remote_chrome
