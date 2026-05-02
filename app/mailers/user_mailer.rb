class UserMailer < ApplicationMailer
  default from: "from@example.com"
  layout "mailer"

  def password_reset
    @user = params[:user]
    @code = params[:code]

    mail(to: @user.email, subject: "Recuperação de Senha")
  end
end
