module ApplicationHelper
  STAGEMANAGER_ICONS = %w[play pause stop repeat list-plus music upload arrow-up arrow-down].freeze

  def fafar_icon(name, class_name: nil)
    classes = [ "icon", class_name ].compact.join(" ")

    sprite = STAGEMANAGER_ICONS.include?(name) ? "stagemanager-icons.svg" : "icons.svg"

    tag.svg(class: classes, aria: { hidden: true }) do
      tag.use(href: "#{asset_path(sprite)}##{name}")
    end
  end
end
