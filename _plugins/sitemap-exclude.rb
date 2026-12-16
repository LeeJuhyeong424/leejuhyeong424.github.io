# frozen_string_literal: true

# 태그 목록(/tags/이름/)과 목록 2쪽부터(/page2/…)는 noindex라 사이트맵에서도 뺀다.
# jekyll-archives 페이지는 _config.yml defaults가 안 먹어서(Archive가 data를 직접 만듦) 여기서 넣는다.
# 사이트맵은 렌더 단계에서 그려지므로(site pre_render 뒤) 여기서 넣은 값이 `doc.sitemap != false` 거르기에 걸린다.
Jekyll::Hooks.register :site, :pre_render do |site|
  site.pages.each do |page|
    next unless page.data.is_a?(Hash)

    tag_page = page.data["layout"] == "tag"
    later_list = page.respond_to?(:pager) && page.pager && page.pager.page > 1
    page.data["sitemap"] = false if tag_page || later_list
  end
end
