require "test_helper"
require_relative "../../lib/pilot_questions"
require_relative "../../lib/pilot_result_check"

class PilotResultCheckTest < ActiveSupport::TestCase
  test "suggests Ja for uppercase original post text from the start of the Oslo date window" do
    travel_to(Time.zone.local(2026, 12, 24)) do
      post = trump_post("Wed, 23 Dec 2026 23:00:00 +0000", "original", "<p>MERRY <strong>CHRISTMAS</strong>!</p>")
      assert_equal [ "Ja", "https://truthsocial.com/@realDonaldTrump/123" ], check(:trump) { trump_feed(post) }
      assert_raises(PilotResultCheck::Pending) { check(:trump) { trump_feed } }
      assert_raises(PilotResultCheck::SourceError) { check(:trump) { "<html/>" } }
    end
  end

  test "leaves the Trump result manual if the closed window has no qualifying post" do
    travel_to(Time.zone.local(2026, 12, 26)) do
      time = "Thu, 24 Dec 2026 12:00:00 +0000"
      ignored = [
        trump_post("Wed, 23 Dec 2026 22:59:59 +0000", "original", "<p>MERRY CHRISTMAS</p>"),
        trump_post("Fri, 25 Dec 2026 23:00:00 +0000", "original", "<p>MERRY CHRISTMAS</p>"),
        trump_post(time, "repost", "<p>MERRY CHRISTMAS</p>"),
        trump_post(time, "quote", "<p>MERRY CHRISTMAS</p>"),
        trump_post(time, "original", "<p>Merry Christmas<img alt='MERRY CHRISTMAS'></p><blockquote><p>MERRY CHRISTMAS</p></blockquote>")
      ]
      assert_nil check(:trump) { trump_feed(*ignored) }
    end
  end

  test "treats only a successful zero count as no earthquakes and waits until readout" do
    travel_to Time.zone.local(2026, 12, 28, 17, 59) do
      assert_raises(PilotResultCheck::Pending) { check(:earthquakes) { flunk "queried early" } }
    end
    travel_to Time.zone.local(2026, 12, 28, 18) do
      assert_equal [ "Ingen", "USGS: 0" ], check(:earthquakes) { "0\n" }
      assert_equal [ "Minst ett", "USGS: 2" ], check(:earthquakes) { "2" }
      assert_raises(PilotResultCheck::SourceError) { check(:earthquakes) { "" } }
    end
  end

  test "reads the exact rental cell and treats equality as not over" do
    travel_to Time.zone.local(2026, 12, 21, 8) do
      assert_raises(PilotResultCheck::Pending) do
        check(:rent) { { dimension: { Tid: { category: { label: { "2025" => "2025" } } } } }.to_json }
      end
      assert_equal "12 000 kr eller mindre", check(:rent) { |url|
        if url.end_with?("/metadata")
          { dimension: { Tid: { category: { label: { "2026" => "2026" } } } } }.to_json
        else
          assert_equal %w[00 2 Husleie 2026], URI.decode_www_form(URI(url).query).map(&:last)
          { updated: "2026-12-21T07:00:00Z", value: [ 12_000 ] }.to_json
        end
      }.first
    end
  end

  test "uses the published November change and not a neighboring retail column" do
    travel_to Time.zone.local(2026, 12, 29, 8) do
      html = <<~HTML
        <table>
          <caption>Varehandelsomsetning. Prosentvis endring</caption>
          <thead>
            <tr><th>Volumindeks. Sesongjustert</th></tr>
            <tr><th>Månedsendring</th></tr>
            <tr><th>November 2026 / Oktober 2026</th></tr>
          </thead>
          <tbody><tr><th>47 Detaljhandel, unntatt motorvogner</th><td>0,0</td><td>3,2</td></tr></tbody>
        </table>
      HTML
      assert_equal "Uendret eller falt", check(:retail) { html }.first
      assert_raises(PilotResultCheck::Pending) do
        check(:retail) { html.sub("November 2026 / Oktober 2026", "Oktober 2026 / September 2026") }
      end
    end
  end

  test "distinguishes missing snow from zero and includes exactly five centimeters" do
    travel_to Time.zone.local(2027, 1, 1) do
      html = <<~HTML
        <p>Viser værobservasjoner fra Oslo (Blindern) målestasjon</p>
        <table><thead><tr><th>Snødybde cm</th></tr></thead><tbody>
          <tr><td><a href="?q=2026-12-30">30.</a></td><td><span class="snow-depth__value">9,0</span></td></tr>
          <tr><td><a href="?q=2026-12-31">31.</a></td><td><span class="snow-depth__value">5,0</span></td></tr>
        </tbody></table>
      HTML
      assert_equal "Minst 5 cm", check(:snow) { html }.first
      assert_equal "Under 5 cm", check(:snow) { html.sub("5,0", "0,0") }.first
      assert_raises(PilotResultCheck::Pending) { check(:snow) { html.sub("5,0", "") } }
    end
  end

  private

    def trump_feed(*items)
      <<~XML
        <rss xmlns:archive="https://www.trumpstruth.org/rss-extensions" xmlns:truth="https://truthsocial.com/ns">
          <channel>#{items.join}</channel>
        </rss>
      XML
    end

    def trump_post(date, type, html)
      <<~XML
        <item>
          <pubDate>#{date}</pubDate>
          <archive:postType>#{type}</archive:postType>
          <truth:originalUrl>https://truthsocial.com/@realDonaldTrump/123</truth:originalUrl>
          <description><![CDATA[#{html}]]></description>
        </item>
      XML
    end

    def check(key, &fetch)
      PilotResultCheck.call(key, PilotQuestions::ENTRIES.fetch(key), fetch: fetch)
    end
end
