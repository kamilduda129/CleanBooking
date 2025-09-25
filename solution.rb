# you can write to stdout for debugging purposes, e.g.
# puts "this is a debug message"

def solution(s)
  # Split the string into rows
  rows = s.split("\n")
  
  # Keep the header row (first row)
  header = rows[0]
  
  # Filter out defective rows (rows containing "NULL")
  filtered_rows = rows[1..-1].reject do |row|
    cells = row.split(",")
    cells.any? { |cell| cell == "NULL" }
  end
  
  # Combine header with filtered rows
  result_rows = [header] + filtered_rows
  
  # Join back into CSV format
  result_rows.join("\n")
end

