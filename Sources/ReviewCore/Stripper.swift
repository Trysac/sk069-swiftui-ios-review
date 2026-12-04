/// Produces one "code view" per source line: comments and string contents are
/// replaced by spaces, so rules never match inside them. Line count is preserved.
public enum Stripper {
    public static func codeLines(_ text: String) -> [String] {
        let chars = Array(text)
        var out: [String] = []
        var current: [Character] = []
        var blockDepth = 0
        var inString = false
        var inLineComment = false
        var i = 0
        while i < chars.count {
            let c = chars[i]
            let next: Character? = i + 1 < chars.count ? chars[i + 1] : nil
            if c == "\n" {
                out.append(String(current))
                current = []
                inLineComment = false
                i += 1
                continue
            }
            if inLineComment {
                current.append(" ")
                i += 1
                continue
            }
            if blockDepth > 0 {
                if c == "*" && next == "/" {
                    blockDepth -= 1
                    current.append(" "); current.append(" ")
                    i += 2
                } else if c == "/" && next == "*" {
                    blockDepth += 1
                    current.append(" "); current.append(" ")
                    i += 2
                } else {
                    current.append(" ")
                    i += 1
                }
                continue
            }
            if inString {
                if c == "\\" && next != nil && next != "\n" {
                    current.append(" "); current.append(" ")
                    i += 2
                } else if c == "\"" {
                    inString = false
                    current.append("\"")
                    i += 1
                } else {
                    current.append(" ")
                    i += 1
                }
                continue
            }
            if c == "/" && next == "/" {
                inLineComment = true
                current.append(" "); current.append(" ")
                i += 2
            } else if c == "/" && next == "*" {
                blockDepth = 1
                current.append(" "); current.append(" ")
                i += 2
            } else if c == "\"" {
                inString = true
                current.append("\"")
                i += 1
            } else {
                current.append(c)
                i += 1
            }
        }
        out.append(String(current))
        return out
    }
}
