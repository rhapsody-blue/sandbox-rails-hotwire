# Do not wrap invalid fields in <div class="field_with_errors">: the forms mark
# them with aria-invalid and render the messages themselves.
Rails.application.config.action_view.field_error_proc = proc { |html_tag, _instance| html_tag }
