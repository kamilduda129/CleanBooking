module Agency::TeamsHelper
  def team_member_count_badge(team)
    count = team.member_count
    content_tag :span, "#{count} member#{'s' if count != 1}",
                class: "text-sm text-gray-500"
  end

  def team_icon_class
    "w-10 h-10 rounded-full bg-blue-100 flex items-center justify-center"
  end

  def team_icon
    content_tag :i, "", class: "w-6 h-6 text-blue-600", "data-lucide": "users"
  end
end
