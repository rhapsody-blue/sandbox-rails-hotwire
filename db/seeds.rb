# Sample tasks for local development. Idempotent: run with `bin/rails db:seed`.
[
  { title: "Prepare project proposal", description: "Outline goals, scope, and timeline.", status: :in_progress },
  { title: "Review pull requests", description: "Check the open PRs before the weekly sync.", status: :todo },
  { title: "Set up CI pipeline", description: nil, status: :done }
].each do |attributes|
  Task.find_or_create_by!(title: attributes[:title]) do |task|
    task.assign_attributes(attributes)
  end
end
