module TasksHelper
  STATUS_BADGE_COLORS = {
    "todo" => "bg-secondary text-secondary-foreground",
    "in_progress" => "bg-orange-50 text-orange-700",
    "done" => "bg-emerald-50 text-emerald-700"
  }.freeze

  def status_badge(status)
    tag.span(
      Task.human_status(status),
      class: class_names(
        "inline-flex h-5 w-fit shrink-0 items-center justify-center rounded-4xl px-2 py-1 " \
        "text-[10px] font-medium whitespace-nowrap",
        STATUS_BADGE_COLORS.fetch(status.to_s)
      )
    )
  end

  def status_options
    Task.statuses.keys.map { |status| [ Task.human_status(status), status ] }
  end

  def delete_confirmation(task)
    "Delete “#{task.title}”? This action cannot be undone."
  end

  # Field-level validation messages, e.g. "Title is required".
  def field_errors(record, attribute)
    messages = record.errors.full_messages_for(attribute)
    return if messages.empty?

    tag.p(messages.join(", "), id: field_error_id(record, attribute), class: "text-xs font-normal text-destructive")
  end

  def field_error_id(record, attribute)
    "#{record.model_name.param_key}_#{attribute}_error"
  end

  # aria attributes linking an invalid field to its messages.
  def field_aria(record, attribute)
    return {} unless record.errors.include?(attribute)

    { invalid: true, describedby: field_error_id(record, attribute) }
  end
end
