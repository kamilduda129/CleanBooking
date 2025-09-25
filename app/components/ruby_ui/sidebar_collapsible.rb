module RubyUI
  class SidebarCollapsible < Base
    include Phlex::Rails::Helpers::ContentTag

    def initialize(icon:, label:, submenu:)
      @icon = icon
      @label = label
      @submenu = submenu
    end

    def view_template
      current_path = helpers.request.path
      is_open = @submenu.any? { |item| current_path == item[:href] }

      div(
        x_show: "sidebarOpen",
        class: "mb-2",
        "x-data": "{ open: #{is_open} }"
      ) do
        button(
          type: "button",
          class:
            "flex items-center w-full px-6 py-2 rounded-t-lg font-sans antialiased font-medium focus:outline-none",
          "@click": "open = !open",
          ":class":
            "{ 'bg-blue-50 text-blue-600': open, 'text-gray-700': !open }"
        ) do
          # lucide_icon(@icon, "class" => "w-6 h-6")
          span(
            class:
              "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
          ) { @label }
          # lucide_icon(
          #   "arrow-down",
          #   "class" => "ml-auto transition-transform",
          #   :":class" => "{'rotate-180': open}"
          # )
        end
        div(
          class: "py-1 space-y-1 bg-blue-50 rounded-b-lg",
          "x-show": "open",
          "x-cloak": true
        ) do
          @submenu.each do |item|
            is_active = current_path == item[:href]
            a(
              href: item[:href],
              class: [
                "block py-2 text-sm font-sans antialiased",
                (
                  if is_active
                    "text-blue-600 font-medium"
                  else
                    "text-gray-500 hover:text-blue-600"
                  end
                )
              ].join(" "),
              style: "padding-left: 56px;"
            ) { item[:label] }
          end
        end
      end
    end
  end
end
