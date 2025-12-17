# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

module ApplicationHelper
  # Keep nav links looking consistent and highlight the current page
  def nav_link_to(text, path, active_if:)
    base = "group relative rounded-lg px-3 py-2 font-medium"
    if active_if
      classes = "#{base} text-white bg-[#1F4E9F]"
      underline = "" # background already shows the active state
    else
      classes = "#{base} text-slate-700 hover:text-[#1A438C]"
      underline = '<span class="absolute left-3 right-3 -bottom-[2px] h-[2px] rounded bg-[#1F4E9F] scale-x-0 group-hover:scale-x-100 transition-transform origin-left"></span>'.html_safe
    end

    link_to(path, class: classes, "aria-current": (active_if ? "page" : "false")) do
      concat text
      concat underline
    end
  end
end
