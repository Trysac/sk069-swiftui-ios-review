# Lite scanner for swiftui-review rules R01 R02 R03 R04 R06 R08 (line rules only).
# Used by scan.sh. Text analysis only: the code is never executed.
# Block comments are tracked across lines; string contents are blanked.
BEGIN { inblock = 0; prev = "" }
{
    line = $0
    rest = line
    code = ""
    while (1) {
        if (inblock) {
            i = index(rest, "*/")
            if (i == 0) { rest = ""; break }
            rest = substr(rest, i + 2)
            inblock = 0
        }
        i = index(rest, "/*")
        if (i == 0) { code = code rest; break }
        code = code substr(rest, 1, i - 1) " "
        rest = substr(rest, i + 2)
        inblock = 1
    }
    stripped = code
    gsub(/"[^"]*"/, "\"\"", stripped)
    sub(/\/\/.*$/, "", stripped)
    if (stripped ~ /^[ \t]*$/) { prev = line; next }
    if (stripped ~ /@ObservedObject[ \t]+(private[ \t]+|fileprivate[ \t]+)?(var|let)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*(:[^=]+)?=/) {
        report("SK069-R01", "@ObservedObject is initialized in the view; use @StateObject")
    }
    if (stripped ~ /@State[ \t]+(var|let)[ \t]/ && stripped !~ /private|fileprivate/) {
        report("SK069-R02", "@State is not private; keep view state private to the view")
    }
    if (stripped ~ /class[ \t]+[A-Za-z_][A-Za-z0-9_]*[^{]*:[^{]*ObservableObject/ && stripped !~ /@MainActor/ && prev !~ /@MainActor/) {
        report("SK069-R03", "ObservableObject class is not isolated to @MainActor")
    }
    if (stripped ~ /@unchecked[ \t]+Sendable/ && line !~ /\/\// && prev !~ /\/\//) {
        report("SK069-R04", "@unchecked Sendable without a justification comment")
    }
    if (stripped ~ /ForEach\([ \t]*0[ \t]*\.\.</ || index(stripped, "id: " sprintf("%c", 92) ".self") > 0) {
        report("SK069-R06", "ForEach over an index range or id keypath; use identifiable stable data")
    }
    if (stripped ~ /AnyView\(/) {
        report("SK069-R08", "AnyView erases the type; @ViewBuilder or a generic view is enough")
    }
    prev = line
}

function report(rule, msg) {
    printf "%s:%d: %s %s\n", FILENAME, FNR, rule, msg
}
