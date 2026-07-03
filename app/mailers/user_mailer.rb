class UserMailer < ApplicationMailer
  default from: "from@example.com"
  layout "mailer"

  def password_reset
    @user = params[:user]
    @code = params[:code]

    mail(to: @user.email, subject: "Recuperação de Senha")
  end

  def welcome_email(user, temp_password)
    @user = user
    @temp_password = temp_password

    mail(to: @user.email, subject: "Bem-vindo ao Acervo Imob, seu cadastro foi realizado com sucesso!")
  end
end
