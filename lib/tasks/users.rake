namespace :users do
  desc "Grant the admin role: bin/rails \"users:grant_admin[alice@example.com]\""
  task :grant_admin, [ :email_address ] => :environment do |_task, args|
    UsersRoleTask.update!(args[:email_address], :admin)
  end

  desc "Revoke the admin role: bin/rails \"users:revoke_admin[alice@example.com]\""
  task :revoke_admin, [ :email_address ] => :environment do |_task, args|
    UsersRoleTask.update!(args[:email_address], :user)
  end
end

module UsersRoleTask
  def self.update!(email_address, role)
    abort "Usage: bin/rails \"users:grant_admin[EMAIL]\"" if email_address.blank?

    user = User.find_by(email_address: email_address.strip.downcase)
    abort "User not found: #{email_address}" unless user

    user.update!(role: role)
    puts "#{user.email_address} is now #{user.role}. It takes effect on the next request."
  end
end
