module DosingsHelper
  def dosed_when(dosing)
    return "just now" if dosing.created_at > 5.minutes.ago

    "at #{dosing.created_at.strftime("%I:%M %P")}"
  end
end
