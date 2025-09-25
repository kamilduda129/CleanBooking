module RubyUI
  include Phlex::Rails::Helpers::ContentTag
  class Topbar < Base
    def initialize(title:)
      @title = title
    end

    def view_template
      header(
        class: "w-full h-24 bg-blue-500 flex items-start justify-between z-20",
        ":style":
          "`${sidebarOpen ? 'margin-left: 18rem; width: calc(100% - 18rem);' : 'margin-left: 4rem; margin-right: 0; width: calc(100% - 4rem);'} height: 7rem; transition: margin 0.5s;`"
      ) do
        div(class: "relative w-full h-full") do
          button(
            type: "button",
            class: "absolute top-0 left-8 text-white focus:outline-none mt-4",
            style: "margin-left: 2rem;",
            "@click": "sidebarOpen = !sidebarOpen"
          ) {
            # lucide_icon("menu", "class" => "w-7 h-7")
          }
        end

        div(
          class: "flex items-start space-x-6 pr-8 mt-4",
          style: "margin-right: 2rem;"
        ) do
          a(
            href: "https://cleanbooking.io/",
            target: "_blank",
            rel: "noopener noreferrer"
          ) {
            # lucide_icon("home", "class" => "w-9 h-9")
          }
          span(
            class: "text-white font-medium text-base",
            style: "margin-left: 1.5rem;"
          ) { "superadmin@mail.com" }
          # lucide_icon("chevron-down", "class " => "ml-4 w-5 h-5 text-white")
        end
      end

      div(
        class: "relative",
        ":style":
          "`${sidebarOpen ? 'margin-left: 18rem;' : 'margin-left: 4rem;'} height: 4rem; transition: margin 0.5s;`"
      ) do
        div(
          class: "bg-white rounded-lg shadow px-8 py-6",
          style: "margin: -2rem 2rem 0 2rem; z-index: 20; position: relative;"
        ) { h1(class: "text-2xl font-bold text-gray-800") { @title } }
      end
    end
  end
end
