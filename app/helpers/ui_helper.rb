# Tailwind class sets for the UI primitives, adapted from the shadcn/ui
# components of sandbox-nextjs. There is no tailwind-merge here, so callers add
# only classes that do not conflict with these (pick a variant/size instead).
module UiHelper
  BUTTON_BASE = "inline-flex shrink-0 items-center rounded-lg border border-transparent " \
                "bg-clip-padding font-medium whitespace-nowrap transition-all outline-none select-none " \
                "focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 active:translate-y-px " \
                "disabled:pointer-events-none disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0".freeze

  BUTTON_VARIANTS = {
    default: "bg-primary text-primary-foreground hover:bg-primary/80",
    outline: "border-border bg-background hover:bg-muted hover:text-foreground",
    ghost: "hover:bg-muted hover:text-foreground",
    destructive: "bg-destructive/10 text-destructive hover:bg-destructive/20 " \
                 "focus-visible:border-destructive/40 focus-visible:ring-destructive/20",
    destructive_outline: "border-border bg-background text-destructive hover:bg-destructive/10"
  }.freeze

  # Sizes also set the horizontal alignment, so :menu can left-align its content.
  BUTTON_SIZES = {
    default: "h-8 justify-center gap-2 px-2.5 text-sm",
    form: "h-9 justify-center gap-2 px-3 text-xs",
    icon: "size-8 justify-center",
    menu: "h-7 w-full justify-start gap-2 px-2.5 text-xs"
  }.freeze

  FIELD_CLASSES = "w-full min-w-0 rounded-lg border border-input bg-transparent px-2.5 text-sm font-normal " \
                  "text-foreground transition-colors outline-none placeholder:text-muted-foreground " \
                  "focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 " \
                  "aria-invalid:border-destructive aria-invalid:ring-3 aria-invalid:ring-destructive/20".freeze

  CARD_CLASSES = "flex flex-col overflow-hidden bg-card text-sm text-card-foreground shadow-sm ring-1 ring-foreground/5".freeze

  # lucide icons (ISC License, https://lucide.dev), stroke paths only.
  ICONS = {
    arrow_left: '<path d="m12 19-7-7 7-7"/><path d="M19 12H5"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    chevron_down: '<path d="m6 9 6 6 6-6"/>',
    circle_alert: '<circle cx="12" cy="12" r="10"/><line x1="12" x2="12" y1="8" y2="12"/>' \
                  '<line x1="12" x2="12.01" y1="16" y2="16"/>',
    log_out: '<path d="m16 17 5-5-5-5"/><path d="M21 12H9"/><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>',
    list_todo: '<rect x="3" y="5" width="6" height="6" rx="1"/><path d="m3 17 2 2 4-4"/>' \
               '<path d="M13 6h8"/><path d="M13 12h8"/><path d="M13 18h8"/>',
    plus: '<path d="M5 12h14"/><path d="M12 5v14"/>',
    trash: '<path d="M3 6h18"/><path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"/>' \
           '<path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/>' \
           '<line x1="10" x2="10" y1="11" y2="17"/><line x1="14" x2="14" y1="11" y2="17"/>'
  }.freeze

  def button_classes(variant: :default, size: :default, extra: nil)
    class_names(BUTTON_BASE, BUTTON_VARIANTS.fetch(variant), BUTTON_SIZES.fetch(size), extra)
  end

  def field_classes(extra = nil)
    class_names(FIELD_CLASSES, extra)
  end

  def card_classes(extra = nil)
    class_names(CARD_CLASSES, extra)
  end

  # Inline SVG icon. ICONS holds trusted constants only.
  def icon(name, size: 16, stroke_width: 2, **options)
    tag.svg(
      ICONS.fetch(name).html_safe, # rubocop:disable Rails/OutputSafety
      xmlns: "http://www.w3.org/2000/svg", width: size, height: size, viewBox: "0 0 24 24",
      fill: "none", stroke: "currentColor", "stroke-width": stroke_width,
      "stroke-linecap": "round", "stroke-linejoin": "round", aria: { hidden: true }, **options
    )
  end

  # Page container: the wide variant for lists, the narrow one for forms and details.
  def page_content(narrow: false, &)
    tag.section(
      class: class_names(
        "mx-auto w-full pt-10 pb-6 max-md:px-4 max-md:pt-7",
        narrow ? "max-w-[870px] px-6" : "max-w-[1120px] px-6 md:px-[42px]"
      ), &
    )
  end
end
