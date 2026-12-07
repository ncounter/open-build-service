# Workaround for Chrome 158+ with Capybara 3.40.0.
#
# On every session reset Capybara's Chrome driver calls
#   Storage.clearDataForOrigin(origin: '*', ...)
# and Chrome 158 rejects the '*' origin with "invalid argument: * is not a valid URL", which makes every
# feature spec fail in its teardown. Until a Capybara release contains the fix, fall back to clearing
# the cookies of all origins.
#
# Upstream issues and pull requests:
# https://github.com/teamcapybara/capybara/issues/2865
# https://github.com/teamcapybara/capybara/pull/2867
# https://github.com/teamcapybara/capybara/pull/2868
#
# This file can be removed once Capybara is upgraded to a version containing the fix.
require 'capybara/selenium/driver'

module ChromeResetOriginPatch
  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetOriginPatch)
