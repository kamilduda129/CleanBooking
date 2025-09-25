module RubyUI
  class Sidebar < Base
    include Phlex::Rails::Helpers::ContentTag
    def view_template
      aside(
        class:
          "fixed left-0 inset-y-0 top-0 bg-white shadow flex flex-col z-30 transition-all duration-300",
        ":style":
          "`${sidebarOpen ? 'width: 18rem;' : 'width: 4rem;'} transition: margin 0.5;`"
      ) do
        nav(class: "flex-1 overflow-y-auto py-4 space-y-2") do
          # Dashboard
          div(
            x_show: "sidebarOpen",
            class: "mb-1 text-xs text-gray-400 px-4 py-1",
            style: "letter-spacing: 0.15em;"
          ) { "DASHBOARD" }
          a(href: "/admin", class: active_link_class("/admin")) do
            # lucide_icon("flame", "class" => "w-6 h-6 stroke-blue-600")
            span(
              x_show: "sidebarOpen",
              class:
                "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
            ) { "Dashboard" }
          end

          # Package Management
          div(
            x_show: "sidebarOpen",
            class: "mb-1 text-xs text-gray-400 px-4 py-1",
            style: "letter-spacing: 0.15em;"
          ) { "PACKAGE MANAGEMENT" }
          render RubyUI::SidebarCollapsible.new(
                   icon: "package",
                   label: "Package Management",
                   submenu: [
                     { label: "Create New", href: "/admin/packages/new" },
                     { label: "Packages", href: "/admin/packages" }
                   ]
                 )

          # Manage Orders
          a(
            href: "/admin/manage/orders",
            class: active_link_class("/admin/manage/orders")
          ) do
            # lucide_icon("list-ordered", "class" => "w-6 h-6 stroke-blue-600")
            span(
              x_show: "sidebarOpen",
              class:
                "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
            ) { "Manage Orders" }
          end

          # Agencies
          div(
            x_show: "sidebarOpen",
            class: "mb-1 text-xs text-gray-400 px-4 py-1",
            style: "letter-spacing: 0.15em;"
          ) { "Agencies" }
          render RubyUI::SidebarCollapsible.new(
                   icon: "circle-user",
                   label: "Agencies",
                   submenu: [
                     { label: "Create Agency", href: "/admin/agencies/new" },
                     { label: "All Agencies", href: "/admin/agencies" }
                   ]
                 )

          # Support Tickets
          render RubyUI::SidebarCollapsible.new(
                   icon: "git-pull-request-arrow",
                   label: "Support Tickets",
                   submenu: [
                     {
                       label: "User Tickets",
                       href: "/admin/manage/tickets/user"
                     }
                   ]
                 )

          # Staff and Roles
          div(
            x_show: "sidebarOpen",
            class: "mb-1 text-xs text-gray-400 px-4 py-1",
            style: "letter-spacing: 0.15em;"
          ) { "STAFF AND ROLES" }
          a(href: "/admin/role", class: active_link_class("/admin/role")) do
            # lucide_icon("contact-round", "class" => "w-6 h-6 stroke-blue-600")
            span(
              x_show: "sidebarOpen",
              class:
                "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
            ) { "Manage Role" }
          end

          # Manage Staff
          a(href: "/admin/staff", class: active_link_class("/admin/staff")) do
            # lucide_icon("contact", "class" => "w-6 h-6 stroke-blue-600")
            span(
              x_show: "sidebarOpen",
              class:
                "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
            ) { "Manage Staff" }
          end

          # Manage Domain
          render RubyUI::SidebarCollapsible.new(
                   icon: "file",
                   label: "Manage Domain",
                   submenu: [
                     { label: "Domain Settings", href: "/admin/domains" }
                   ]
                 )

          # Manage Payment Gateway
          render RubyUI::SidebarCollapsible.new(
                   icon: "badge-dollar-sign",
                   label: "Payment Gateway",
                   submenu: [
                     { label: "Currency", href: "/admin/manage/currency" },
                     { label: "Gateway", href: "/admin/payment-gateway" }
                   ]
                 )

          # General
          div(
            x_show: "sidebarOpen",
            class: "mb-1 text-xs text-gray-400 px-4 py-1",
            style: "letter-spacing: 0.15em;"
          ) { "GENERAL" }
          render RubyUI::SidebarCollapsible.new(
                   icon: "cog",
                   label: "General Settings",
                   submenu: [
                     {
                       label: "Site Settings",
                       href: "/admin/general/site-settings"
                     },
                     {
                       label: "Logo & Favicon",
                       href: "/admin/general/logo-favicon"
                     },
                     {
                       label: "Email Config",
                       href: "/admin/general/email-config"
                     },
                     {
                       label: "Cookie Consent",
                       href: "/admin/general/cookie-consent"
                     }
                   ]
                 )

          # Frontend Settings
          render RubyUI::SidebarCollapsible.new(
                   icon: "calendar",
                   label: "Frontend Settings",
                   submenu: [
                     {
                       label: "Hero Section",
                       href: "/admin/frontend/hero-section"
                     },
                     {
                       label: "Pages Settings",
                       href: "/admin/frontend/pages-settings"
                     },
                     { label: "Services", href: "/admin/frontend/services" },
                     {
                       label: "Testimonials",
                       href: "/admin/frontend/testimonials"
                     },
                     {
                       label: "Blog Category",
                       href: "/admin/frontend/blog-category"
                     },
                     {
                       label: "Manage Blog",
                       href: "/admin/frontend/manage-blog"
                     },
                     {
                       label: "Seo Settings",
                       href: "/admin/frontend/seo-settings"
                     }
                   ]
                 )

          # Clear Cache
          a(href: "/admin/cache", class: active_link_class("/admin/cache")) do
            # lucide_icon("brush", "class" => "w-6 h-6 stroke-blue-600")
            span(
              x_show: "sidebarOpen",
              class:
                "font-sans font-medium text-gray-500 tracking-wider hover:text-blue-600 pl-6 py-1"
            ) { "Clear Cache" }
          end
        end

        # Footer
        div(class: "my-auto flex items-center justify-center py-8") do
          span(
            x_show: "sidebarOpen",
            class: "text-blue-600 text-sm font-sans antialiased"
          ) { "Version : 1.0" }
        end
      end
    end

    private

    def active_link_class(path)
      base =
        "flex items-center pl-6 py-2 rounded-lg font-sans antialiased font-medium cursor-pointer"
      if helpers.current_page?(path)
        "#{base} bg-blue-50 text-blue-600"
      else
        "#{base} text-gray-700 hover:bg-blue-50"
      end
    end
  end
end
