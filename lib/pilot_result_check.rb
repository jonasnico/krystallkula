require "net/http"
require "nokogiri"
require "json"

class PilotResultCheck
  class Pending < StandardError; end
  class SourceError < StandardError; end

  RENT_URL = "https://data.ssb.no/api/pxwebapi/v2/tables/09895"

  def self.call(key, entry, fetch: method(:fetch))
    return unless entry.key?(:check_after)
    raise Pending, "for tidlig å sjekke kilden" if Time.current < Time.zone.local(*entry.fetch(:check_after))

    index, evidence = case key
    when :rent
      rent(fetch)
    when :earthquakes
      count = fetch.call(entry.fetch(:source_url)).strip
      raise SourceError, "USGS returnerte ikke et gyldig antall" unless count.match?(/\A\d+\z/)

      [ count.to_i.zero? ? 0 : 1, "USGS: #{count}" ]
    when :retail
      retail(fetch.call(entry.fetch(:source_url)))
    when :snow
      snow(fetch.call(entry.fetch(:source_url)))
    else
      raise ArgumentError, "Ukjent fasitsjekk: #{key}"
    end
    [ entry.fetch(:answers).fetch(index), evidence ]
  end

  def self.rent(fetch)
    metadata = JSON.parse(fetch.call("#{RENT_URL}/metadata"))
    periods = metadata.dig("dimension", "Tid", "category", "label")
    raise SourceError, "SSB returnerte ikke en gyldig årsliste" unless periods.is_a?(Hash)
    raise Pending, "SSB har ikke publisert 2026-tallet" unless periods.key?("2026")

    query = URI.encode_www_form({
      "valueCodes[Soner2]" => "00", "valueCodes[AntRom]" => "2",
      "valueCodes[ContentsCode]" => "Husleie", "valueCodes[Tid]" => "2026"
    })
    data = JSON.parse(fetch.call("#{RENT_URL}/data?#{query}"))
    raise SourceError, "Leietallet må sjekkes i den opprinnelige publiseringen" unless
      data["updated"].to_s.start_with?("2026-12-21T")

    values = data["value"]
    raise SourceError, "SSB returnerte ikke cellen vi ba om" unless values.is_a?(Array) && values.size == 1
    raise Pending, "SSB mangler tallet" if values.first.nil?
    raise SourceError, "SSB returnerte ikke et gyldig leiebeløp" unless values.first.is_a?(Numeric) && values.first.positive?

    [ values.first > 12_000 ? 0 : 1, "SSB: #{values.first} kr" ]
  rescue JSON::ParserError
    raise SourceError, "SSB returnerte ugyldige data"
  end

  def self.retail(html)
    table = Nokogiri::HTML(html).css("table").find do |node|
      node.at_css("caption")&.text&.include?("Varehandelsomsetning. Prosentvis endring")
    end
    raise SourceError, "Fant ikke SSBs tabell for prosentvis endring" unless table

    headings = table.css("thead tr")
    month = headings.last&.at_css("th")&.text&.strip
    raise SourceError, "Fant ikke kolonnen for sesongjustert månedsendring" unless
      headings[0]&.at_css("th")&.text&.start_with?("Volumindeks. Sesongjustert") &&
      headings[1]&.at_css("th")&.text&.strip == "Månedsendring" && month.present?
    raise Pending, "SSB viser fortsatt oktober-tallet" if month == "Oktober 2026 / September 2026"
    raise SourceError, "November-tallet må sjekkes i den opprinnelige publiseringen" unless month == "November 2026 / Oktober 2026"

    row = table.css("tbody tr").find { |node| node.at_css("th")&.text&.match?(/\A47\s+Detaljhandel/) }
    value = decimal(row&.at_css("td")&.text)
    [ value.positive? ? 0 : 1, "SSB: #{value.to_s.tr('.', ',')} %" ]
  end

  def self.snow(html)
    document = Nokogiri::HTML(html)
    raise SourceError, "Fant ikke observasjonstabellen for Oslo (Blindern)" unless
      document.text.include?("Viser værobservasjoner fra Oslo (Blindern) målestasjon") && document.css("th").any? { |cell| cell.text.include?("Snødybde") }

    row = document.css("tbody tr").find { |node| node.at_css('a[href$="?q=2026-12-31"]') }
    value = decimal(row&.at_css(".snow-depth__value")&.text)
    raise SourceError, "Yr returnerte negativ snødybde" if value.negative?

    [ value >= 5 ? 0 : 1, "Yr: #{value.to_s.tr('.', ',')} cm" ]
  end

  def self.decimal(text)
    value = text.to_s.strip.tr("−,", "-.")
    raise Pending, "kilden har ikke et tall for perioden" if [ "", "-", "–", ".", "..", ":" ].include?(value)
    raise SourceError, "Kilden returnerte ikke et gyldig tall" unless value.match?(/\A-?\d+(?:\.\d+)?\z/)

    Float(value)
  end

  def self.fetch(url)
    uri = URI(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      http.get(uri.request_uri)
    end
    raise SourceError, "#{uri.host} svarte HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  rescue Timeout::Error, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError, Net::HTTPBadResponse => error
    raise SourceError, "Kunne ikke lese #{uri.host} (#{error.class})"
  end
end
