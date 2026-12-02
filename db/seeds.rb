# Development data: run with `bin/rails db:seed` (idempotent).
# The passwords are for local development only.
users = {
  "alice@example.com" => :user,
  "bob@example.com" => :user
}.to_h do |email_address, role|
  user = User.find_or_create_by!(email_address: email_address) do |new_user|
    new_user.password = "password"
    new_user.role = role
  end
  [ email_address, user ]
end

[
  { owner: "alice@example.com", title: "Prepare project proposal", description: "Outline goals, scope, and timeline.", status: :in_progress },
  { owner: "alice@example.com", title: "Review pull requests", description: "Check the open PRs before the weekly sync.", status: :todo },
  { owner: "bob@example.com", title: "Set up CI pipeline", description: nil, status: :done }
].each do |attributes|
  owner = users.fetch(attributes.delete(:owner))
  owner.tasks.find_or_create_by!(title: attributes[:title]) do |task|
    task.assign_attributes(attributes)
  end
end
