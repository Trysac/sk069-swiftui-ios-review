import Foundation

public enum FileCollector {
    /// Returns (display path, absolute path) pairs for every .swift file, sorted by display path.
    /// Returns nil when the path does not exist.
    public static func collect(_ path: String) -> [(display: String, full: String)]? {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDir) else { return nil }
        if !isDir.boolValue {
            return path.hasSuffix(".swift") ? [(display: (path as NSString).lastPathComponent, full: path)] : []
        }
        guard let enumerator = fm.enumerator(atPath: path) else { return nil }
        var result: [(display: String, full: String)] = []
        while let rel = enumerator.nextObject() as? String {
            let parts = rel.split(separator: "/").map(String.init)
            if parts.contains(where: { $0.hasPrefix(".") || $0 == "Packages" }) { continue }
            if rel.hasSuffix(".swift") {
                result.append((display: rel, full: path + "/" + rel))
            }
        }
        return result.sorted { $0.display < $1.display }
    }
}
