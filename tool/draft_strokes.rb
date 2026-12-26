#!/usr/bin/env ruby
# frozen_string_literal: true

# Drafts handwriting paths for a script's letters, for the tracing pad.
#
#   ruby tool/draft_strokes.rb tamil build/stroke_fonts/NotoSansTamil-Medium.ttf
#   ruby tool/draft_strokes.rb malayalam build/stroke_fonts/NotoSansMalayalam-Medium.ttf --dry-run
#
# Writes assets/alphabets/strokes/<language>.yaml: every letter of
# lib/courses/alphabets/<language>.dart, as a list of strokes in SVG path
# syntax inside a 100-unit square (the format tracing_pad.dart reads).
#
# How a letter is drafted:
#   1. A headless browser draws it in the given font (tool/lib/render_glyphs.js),
#      because only a real shaper places Tamil's pulli or a Malayalam conjunct.
#   2. The ink is thinned to a one-pixel centre line (Zhang-Suen).
#   3. The centre line becomes a graph: pen ends, crossings, and the lines
#      between them. Whiskers shorter than SPUR, left by thinning, are dropped.
#   4. Strokes are walked from the leftmost pen end, carrying straight on
#      through every crossing (the smallest turn), and the pen lifts only when
#      it has nowhere left to go. A small separate blob is a dot, drawn last.
#   5. Each stroke is simplified and smoothed into cubic curves.
#
# This is a draft from a font's shape, not a teacher's stroke order. Check it
# by eye (flutter test test/tracing_pad_test.dart with STROKE_PREVIEW=<dir>
# draws every letter) and correct a letter by hand in the YAML; re-running
# this tool overwrites the whole file.

require 'json'
require 'base64'
require 'open3'
require 'set'
require_relative 'lib/course_audio'

SIZE = 200          # bitmap side; 2 px to a unit
SPUR = 9            # px: thinning whiskers shorter than this go
DOT = 0.2           # a small, solid blob (no wider or taller than this share of the square) is a dot
VIRAMA = ["\u0BCD", "\u0D4D"].freeze # Tamil pulli, Malayalam chandrakkala: drawn as a mark apart
EPSILON = 0.9       # units: how far simplification may stray from the line

language, font, *flags = ARGV
abort 'usage: ruby tool/draft_strokes.rb <language> <font.ttf> [--dry-run]' unless language && font && File.exist?(font)

letters = CourseAudio.letters(language)
abort "no alphabet table for #{language}" if letters.empty?

out, err, status = Open3.capture3('node', File.join(__dir__, 'lib', 'render_glyphs.js'), font, SIZE.to_s, *letters.map { |l| l.end_with?(*VIRAMA) ? "#{l}=#{l.chomp(l[-1])}" : l })
abort err unless status.success?
bitmaps = JSON.parse(out)

N8 = [[-1, -1], [0, -1], [1, -1], [1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0]].freeze

def neighbours(set, (x, y))
  N8.map { |dx, dy| [x + dx, y + dy] }.select { |p| set.include?(p) }
end

# Zhang-Suen thinning of a set of ink pixels.
def thin(ink)
  ink = ink.dup
  loop do
    changed = false
    [0, 1].each do |pass|
      remove = ink.select do |(x, y)|
        ring = N8.map { |dx, dy| ink.include?([x + dx, y + dy]) ? 1 : 0 }
        # P2..P9 clockwise from north: reorder N8 (NW,N,NE,E,SE,S,SW,W) to N,NE,E,SE,S,SW,W,NW
        p = ring[1..] + [ring[0]]
        b = p.sum
        a = (0..7).count { |i| p[i].zero? && p[(i + 1) % 8] == 1 }
        next false unless b.between?(2, 6) && a == 1

        n, e, s, w = p[0], p[2], p[4], p[6]
        pass.zero? ? (n * e * s).zero? && (e * s * w).zero? : (n * e * w).zero? && (n * s * w).zero?
      end
      next if remove.empty?

      remove.each { |pt| ink.delete(pt) }
      changed = true
    end
    break unless changed
  end
  ink
end

def components(set)
  left = set.dup
  groups = []
  until left.empty?
    seed = left.first
    group = Set[seed]
    left.delete(seed)
    queue = [seed]
    until queue.empty?
      neighbours(left, queue.pop).each do |q|
        left.delete(q)
        group << q
        queue << q
      end
    end
    groups << group
  end
  groups
end

# The skeleton as nodes (pen ends and crossings) and the pixel chains between.
def graph(skeleton)
  degree = ->(p) { neighbours(skeleton, p).size }
  special = skeleton.reject { |p| degree.(p) == 2 }
  # A crossing is often a clump of pixels: treat each clump as one node.
  node_of = {}
  components(Set.new(special)).each_with_index { |clump, i| clump.each { |p| node_of[p] = i } }
  nodes = node_of.values.uniq.to_h { |i| [i, node_of.select { |_, v| v == i }.keys] }
  edges = []
  seen = Set.new
  node_of.each_key do |start|
    neighbours(skeleton, start).each do |first|
      next if node_of.key?(first) && node_of[first] == node_of[start]

      chain = [start, first]
      key = [start, first]
      next if seen.include?(key)

      prev = start
      cur = first
      until node_of.key?(cur)
        nxt = neighbours(skeleton, cur).reject { |q| q == prev || chain[-3..]&.include?(q) && q != chain.first }
        nxt = nxt.reject { |q| chain.include?(q) && !node_of.key?(q) }
        break if nxt.empty?

        prev = cur
        cur = nxt.min_by { |q| (q[0] - cur[0]).abs + (q[1] - cur[1]).abs } # prefer straight steps
        chain << cur
      end
      next unless node_of.key?(cur)

      seen << [cur, chain[-2]] << key
      edges << { from: node_of[start], to: node_of[cur], pixels: chain }
    end
  end
  # A loop with no pen end or crossing: open it at its leftmost pixel.
  loose = skeleton - Set.new(edges.flat_map { |e| e[:pixels] }) - Set.new(node_of.keys)
  components(loose).each do |ring|
    start = ring.min_by { |x, y| [x, y] }
    order = [start]
    prev = nil
    cur = start
    loop do
      nxt = neighbours(ring, cur).reject { |q| q == prev || order.include?(q) }
      break if nxt.empty?

      # Go down first from the leftmost point: anticlockwise, as loops are drawn.
      prev = cur
      cur = order.size == 1 ? nxt.max_by { |q| q[1] } : nxt.first
      order << cur
    end
    id = nodes.size + 1000 + edges.size
    nodes[id] = [start]
    edges << { from: id, to: id, pixels: order + [start] }
  end
  [nodes, edges]
end

def prune(nodes, edges)
  2.times do
    degree = Hash.new(0)
    edges.each { |e| degree[e[:from]] += 1; degree[e[:to]] += 1 }
    edges = edges.reject do |e|
      short = e[:pixels].size < SPUR
      whisker = (degree[e[:from]] == 1 && degree[e[:to]] >= 3) || (degree[e[:to]] == 1 && degree[e[:from]] >= 3)
      short && whisker
    end
  end
  [nodes, edges]
end

def direction(pixels)
  a = pixels.first
  b = pixels[[6, pixels.size - 1].min]
  len = Math.hypot(b[0] - a[0], b[1] - a[1])
  len.zero? ? [0.0, 0.0] : [(b[0] - a[0]) / len, (b[1] - a[1]) / len]
end

# Walks the graph into pen strokes: leftmost pen end first, straight on
# through crossings, lifting only at a dead end.
def strokes(nodes, edges)
  unused = edges.each_index.to_a
  where = ->(id) { nodes[id].min_by { |x, y| [x, y] } }
  out = []
  until unused.empty?
    degree = Hash.new(0)
    unused.each { |i| degree[edges[i][:from]] += 1; degree[edges[i][:to]] += 1 }
    candidates = unused.flat_map { |i| [edges[i][:from], edges[i][:to]] }.uniq
    ends = candidates.select { |id| degree[id].odd? }
    start = (ends.empty? ? candidates : ends).min_by { |id| x, y = where.(id); x + 0.35 * y }
    path = []
    at = start
    heading = nil
    loop do
      options = unused.select { |i| edges[i][:from] == at || edges[i][:to] == at }
      break if options.empty?

      pick = options.map do |i|
        e = edges[i]
        px = e[:from] == at ? e[:pixels] : e[:pixels].reverse
        d = direction(px)
        turn = heading ? 1 - (d[0] * heading[0] + d[1] * heading[1]) : -px.size * 0.001
        [turn, i, px]
      end.min_by(&:first)
      _, i, px = pick
      unused.delete(i)
      path.concat(path.empty? ? px : px[1..])
      heading = direction(px.reverse).then { |dx, dy| [-dx, -dy] }
      at = edges[i][:from] == at ? edges[i][:to] : edges[i][:from]
    end
    out << path
  end
  out
end

def simplify(points, epsilon)
  return points if points.size < 3

  a = points.first
  b = points.last
  far, index = points[1..-2].each_with_index.map do |p, i|
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    len = Math.hypot(dx, dy)
    d = len.zero? ? Math.hypot(p[0] - a[0], p[1] - a[1]) : ((dy * p[0] - dx * p[1] + b[0] * a[1] - b[1] * a[0]).abs / len)
    [d, i + 1]
  end.max_by(&:first)
  return [a, b] if far <= epsilon

  simplify(points[0..index], epsilon)[0..-2] + simplify(points[index..], epsilon)
end

def fmt(v) = v.clamp(1, 99).round.to_s

# The turn at each point, 0 straight on to 2 doubled back.
def turn(a, b, c)
  u = [b[0] - a[0], b[1] - a[1]]
  v = [c[0] - b[0], c[1] - b[1]]
  lu = Math.hypot(*u)
  lv = Math.hypot(*v)
  return 0 if lu.zero? || lv.zero?

  1 - (u[0] * v[0] + u[1] * v[1]) / (lu * lv)
end

CORNER = 0.6 # a turn sharper than about 65 degrees is a corner, not a curve

# A control point at `from` plus `offset`, its reach held to 40% of the
# segment p1-p2: a long neighbour must not fling a short segment past its ends.
def handle(from, offset, p1, p2)
  limit = 0.4 * Math.hypot(p2[0] - p1[0], p2[1] - p1[1])
  len = Math.hypot(*offset)
  k = len > limit && len.positive? ? limit / len : 1
  [from[0] + offset[0] * k, from[1] + offset[1] * k]
end

# Catmull-Rom through the points, written as cubic Beziers. At a corner the
# curve does not round off: its handle there is zero, so the pen turns sharp
# instead of looping past the point.
def smooth(points)
  closed = points.size > 3 && Math.hypot(points.first[0] - points.last[0], points.first[1] - points.last[1]) < 1.5
  corner = points.each_index.map do |i|
    prev = i.zero? ? (closed ? points[-2] : nil) : points[i - 1]
    nxt = i == points.size - 1 ? (closed ? points[1] : nil) : points[i + 1]
    prev && nxt ? turn(prev, points[i], nxt) > CORNER : true
  end
  d = +"M#{fmt(points[0][0])} #{fmt(points[0][1])}"
  points.each_cons(2).with_index do |(p1, p2), i|
    p0 = i.zero? ? (closed ? points[-2] : p1) : points[i - 1]
    p3 = points[i + 2] || (closed ? points[1] : p2)
    if corner[i] && corner[i + 1]
      d << " L#{fmt(p2[0])} #{fmt(p2[1])}"
      next
    end
c1 = corner[i] ? p1 : handle(p1, [(p2[0] - p0[0]) / 6.0, (p2[1] - p0[1]) / 6.0], p1, p2)
c2 = corner[i + 1] ? p2 : handle(p2, [-(p3[0] - p1[0]) / 6.0, -(p3[1] - p1[1]) / 6.0], p1, p2)
    d << " C#{fmt(c1[0])} #{fmt(c1[1])} #{fmt(c2[0])} #{fmt(c2[1])} #{fmt(p2[0])} #{fmt(p2[1])}"
  end
  d
end

def ink_of(bitmap)
  ink = Set.new
  Base64.decode64(bitmap).bytes.each_with_index { |v, i| ink << [i % SIZE, i / SIZE] if v > 110 }
  ink
end

drafts = {}
letters.each do |letter|
ink = ink_of(bitmaps.fetch(letter))
marks = []
if (base = bitmaps[letter + "=" + letter.chomp(letter[-1])])
  # The mark is what the full letter has that the bare one does not, even
  # where the font joins it on (the pulli touches the top of ண்).
  body = ink_of(base)
  near = Set.new(body.flat_map { |x, y| (-3..3).flat_map { |dx| (-3..3).map { |dy| [x + dx, y + dy] } } })
  marks = components(ink - near).select { |b| b.size > 20 }
  ink = body
end
dots, bodies = components(ink).partition do |b|
  w = b.map(&:first).minmax.reduce(:-).abs + 1
  h = b.map(&:last).minmax.reduce(:-).abs + 1
  [w, h].max < DOT * SIZE && b.size > 0.55 * w * h # solid: a ring has a hole
end
dots += marks
paths = []
  bodies.sort_by { |b| b.map(&:first).min }.each do |body|
    nodes, edges = prune(*graph(thin(body)))
    strokes(nodes, edges).each do |pixels|
      next if pixels.size < 4

      units = simplify(pixels.map { |x, y| [x / 2.0, y / 2.0] }, EPSILON)
      paths << smooth(units)
    end
  end
  dots.sort_by { |b| b.map(&:first).min }.each do |blob|
    cx = blob.sum(&:first) / blob.size / 2.0
    cy = blob.sum(&:last) / blob.size / 2.0
    paths << "M#{fmt(cx)} #{fmt(cy)} v1"
  end
  drafts[letter] = paths
  puts "#{letter}  #{paths.size} stroke#{'s' unless paths.size == 1}"
end

exit if flags.include?('--dry-run')

name = language.capitalize
file = File.join(CourseAudio::ROOT, 'assets', 'alphabets', 'strokes', "#{language}.yaml")
File.open(file, 'w') do |f|
  f.puts "# #{name} handwriting paths, for letter tracing (lib/views/characters/tracing_pad.dart)."
  f.puts '# Each letter is a list of strokes in the order they are written, one per'
  f.puts '# line, in SVG path syntax inside a 100-unit square. A stroke starts where the'
  f.puts '# pen goes down; a short vertical segment (`v1`) is a dot, which a tap also makes.'
  f.puts "#"
  f.puts "# Drafted by tool/draft_strokes.rb from the shapes of #{File.basename(font)}: the"
  f.puts '# order and direction of strokes are a guess until a teacher has checked them.'
  drafts.each do |letter, paths|
    f.puts "#{letter}:"
    paths.each { |p| f.puts "  - #{p}" }
  end
end
puts "wrote #{file.sub("#{CourseAudio::ROOT}/", '')}"
