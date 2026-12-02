@main struct Host {
    static func main() async {
        let mask = await checks()
        print("TOTAL \(mask.nonzeroBitCount)/5")
        precondition(mask == 31)
    }
}
