import Foundation

enum WebSearch {
    static func search(_ q: String) async -> String {
        guard let enc = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://html.duckduckgo.com/html/?q=\(enc)") else { return "" }
        var req = URLRequest(url: url)
        req.timeoutInterval = 10
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        guard let (d, _) = try? await URLSession.shared.data(for: req),
              let html = String(data: d, encoding: .utf8) else { return "" }
        let titles = matches(html, "class=\"result__a\"[^>]*>(.*?)</a>")
        let snippets = matches(html, "class=\"result__snippet\"[^>]*>(.*?)</a>")
        var out: [String] = []
        for i in 0..<min(5, snippets.count) {
            let t = i < titles.count ? titles[i] : ""
            out.append("\(i + 1). \(t)：\(snippets[i])")
        }
        return out.joined(separator: "\n")
    }

    private static func matches(_ s: String, _ pattern: String) -> [String] {
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else { return [] }
        let ns = s as NSString
        return re.matches(in: s, range: NSRange(location: 0, length: ns.length)).compactMap { m in
            guard m.numberOfRanges > 1 else { return nil }
            return clean(ns.substring(with: m.range(at: 1)))
        }
    }

    private static func clean(_ s: String) -> String {
        var t = s.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        for (a, b) in [("&amp;", "&"), ("&quot;", "\""), ("&#x27;", "'"), ("&lt;", "<"), ("&gt;", ">"), ("&nbsp;", " ")] {
            t = t.replacingOccurrences(of: a, with: b)
        }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
