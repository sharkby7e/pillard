# Remembers, in a signed cookie, that this device has entered the dosing password.
module DeviceUnlocking
  extend ActiveSupport::Concern

  COOKIE = :unlocked

  included do
    helper_method :unlocked?
    before_action :renew_unlock
  end

  class_methods do
    # One allowance per visitor, shared by every action that accepts the password.
    def limit_password_attempts(**options)
      rate_limit to: 10, within: 3.minutes, scope: "password",
        with: -> { show_password_error "Too many tries. Wait a few minutes." }, **options
    end
  end

  private

  def correct_password?
    expected = Rails.configuration.x.dosing_password
    expected.present? && ActiveSupport::SecurityUtils.secure_compare(params[:password].to_s, expected)
  end

  # Writes the message into whichever modal sent the password, leaving it open.
  def show_password_error(message)
    render turbo_stream: turbo_stream.update("#{params[:dialog]}_error", message), status: :unprocessable_content
  end

  def unlocked?
    password_fingerprint.present? && cookies.signed[COOKIE] == password_fingerprint
  end

  def unlock_device
    cookies.signed.permanent[COOKIE] = { value: password_fingerprint, httponly: true, same_site: :lax }
  end

  # Browsers cap how long a cookie lasts, so each visit starts the clock again.
  def renew_unlock
    unlock_device if unlocked?
  end

  # Stored in place of the password, so changing the password locks every device again.
  # Keyed with the app's secret, so a copied cookie can't be used to guess the password.
  def password_fingerprint
    password = Rails.configuration.x.dosing_password
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, password) if password
  end
end
