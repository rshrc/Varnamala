# frozen_string_literal: true

# Original, font-independent diagrams for the optional picture lessons.
require 'yaml'
require 'fileutils'

ROOT = File.expand_path('..', __dir__)
OUT = "#{ROOT}/assets/images/vocab/practice"
FileUtils.mkdir_p(OUT)

def draw(id, body)
  File.write("#{OUT}/#{id}.svg", <<~SVG)
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
    #{body}
    </svg>
  SVG
end

# A glossy balloon with a contrasting outline even on the white and black tiles.
COLOURS = {
  'red' => 'E32E38', 'blue' => '1966EF', 'green' => '19A650',
  'yellow' => 'FFDB0B', 'orange' => 'FF861B', 'purple' => '8E37CB',
  'black' => '14151B', 'white' => 'FFFFFF', 'brown' => '8F4B28',
  'pink' => 'FF81BE', 'grey' => '92989F'
}.freeze
COLOURS.each do |name, colour|
  draw(name, <<~SVG)
    <path d="M60 87c-15 12 14 19-3 30" fill="none" stroke="#8194A6" stroke-width="3"/>
    <path d="M60 88l-6 8h12Z" fill="##{colour}" stroke="#8A98AC" stroke-width="1.5"/>
    <path d="M60 90C44 90 24 63 24 41a36 36 0 0 1 72 0c0 22-20 49-36 49Z" fill="##{colour}" stroke="#8194A6" stroke-width="2"/>
    <path d="M36 39Q38 21 55 17" fill="none" stroke="#FFFFFF" stroke-opacity=".62" stroke-width="7" stroke-linecap="round"/>
  SVG
end

DIGITS = [
  'M0 10V5a5 5 0 0 1 10 0v6a5 5 0 0 1-10 0Z',
  'M1 4L6 0v16M1 16h9',
  'M0 4C1-3 14 0 9 7L0 16H10',
  'M0 0h10L4 7c10-1 7 13-4 8',
  'M8 16V0L0 11h11',
  'M10 0H1L0 7c13-5 13 13 0 8',
  'M9 0Q1 1 0 10a5 5 0 1 0 10 1 5 5 0 0 0-10 0',
  'M0 0h10L3 16',
  'M5 8a4 4 0 1 0 0-8 4 4 0 1 0 0 8a5 4 0 1 0 0 8 5 4 0 1 0 0-8',
  'M1 16Q9 15 10 6A5 5 0 1 0 0 5a5 5 0 0 0 10 0'
].freeze

data = YAML.safe_load_file("#{ROOT}/assets/courses/pictures.yaml")
numbers = data.values.flat_map { |group| group.fetch('keys') }.grep(Integer).uniq
numbers.each do |value|
  digits = value.to_s.chars
  scale = [3.1, 94.0 / (digits.size * 15 - 5)].min.round(3)
  x = (120 - scale * (digits.size * 15 - 5)) / 2
  y = (value.between?(1, 20) ? 40 : 60) - scale * 8
  art = +'<rect x="2" y="2" width="116" height="116" rx="27" fill="#DFF4FA" stroke="#7CC8D7" stroke-width="2"/>'
  digits.each_with_index do |digit, index|
    art << %(<path d="#{DIGITS[digit.to_i]}" transform="translate(#{x + index * 15 * scale} #{y}) scale(#{scale})" stroke="#184468" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" fill="none"/>)
  end
  if value.between?(1, 20)
    # Rows of five make the larger amounts countable at a glance.
    columns = value <= 10 ? 5 : 10
    value.times do |i|
      row, col = i.divmod(columns)
      size = columns == 5 ? 16 : 9
      cx = 60 + (col - ([columns, value - row * columns].min - 1) / 2.0) * size
      cy = (value <= columns ? 91 : 82) + row * 18
      fill = (i / 5).even? ? '#008D82' : '#D65624'
      art << %(<circle cx="#{cx}" cy="#{cy}" r="#{size * 0.41}" fill="#{fill}"/>)
    end
  end
  draw(value, art)
end

%w[half quarter one_and_a_half two_and_a_half].zip([2, 1, 6, 10]).each do |id, quarters|
  count = (quarters + 3) / 4
  points = [[[60, 60]], [[32, 60], [88, 60]], [[60, 32], [32, 88], [88, 88]]][count - 1]
  art = points.map.with_index do |(x, y), i|
    wedges = [4, quarters - i * 4].min.times.map do |n|
      %(<path transform="rotate(#{90 * n})" d="M0 0V-24A24 24 0 0 1 24 0Z" fill="#FF9B26" stroke="#FFF4DA" stroke-width="1.5"/>)
    end
    %(<g transform="translate(#{x} #{y}) scale(#{count == 1 ? 1.9 : 1})"><circle r="25" fill="#FFF4DA" stroke="#C37829" stroke-width="2"/>#{wedges.join}</g>)
  end
  draw(id, art.join)
end
