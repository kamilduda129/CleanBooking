module RubyUI
  class KpiCard < Base
    def initialize(icon:, label:, value:, color_class:)
      @icon = icon
      @label = label
      @value = value
      @color_class = color_class
    end

    def view_template
      div(class: "bg-white rounded-lg shadow flex items-center p-6") do
        div(
          class:
            "#{@color_class} rounded-md flex items-center justify-center w-16 h-16 mr-6"
        ) {
          # lucide_icon(@icon, "class" => "w-8 h-8 text-white")
        }
        div do
          div(class: "text-gray-400 ml-2 font-medium mb-1") { @label }
          div(class: "text-2xl font-bold ml-2 text-gray-800") { @value }
        end
      end
    end
  end
end
