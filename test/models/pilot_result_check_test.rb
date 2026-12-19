require "test_helper"
require_relative "../../lib/pilot_questions"
require_relative "../../lib/pilot_result_check"

class PilotResultCheckTest < ActiveSupport::TestCase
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
    def check(key, &fetch)
      PilotResultCheck.call(key, PilotQuestions::ENTRIES.fetch(key), fetch: fetch)
    end
end
