@main struct LayoutHost {
 static func main() {
  let mask = layout_probe()
  print("MASK \(mask) / 127")
  precondition(mask == 127)
 }
}
