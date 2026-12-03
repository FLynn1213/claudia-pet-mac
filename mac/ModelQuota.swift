import Foundation

// 单个模型的周额度（比如 Fable）：Claude Code 插件拿不到，只有 /usage 背后的 get_usage 控制请求里有（rate_limits.model_scoped）。
// 做法：每 5 分钟起一个不发消息的 `claude -p --safe-mode`，发 get_usage，拿到就关掉。不调模型、不耗额度；
// --safe-mode 不加载 hooks / 插件 / MCP，桌宠插件不会在里面跑、不会把状态改回「空闲」。
// 结果存在内存里，读 claude-quota.json 时拼成额外的额度条（label 用服务器给的名字，如 "Fable"）。
final class ModelQuota {
    private(set) var bars: [[String: Any]] = []
    private var busy = false
    private var onUpdate: (() -> Void)?
    static let interval: TimeInterval = 300

    func start(_ onUpdate: @escaping () -> Void) {
        self.onUpdate = onUpdate
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in self?.refresh() }
        Timer.scheduledTimer(withTimeInterval: ModelQuota.interval, repeats: true) { [weak self] _ in self?.refresh() }
    }

    static func claudePath() -> String? {
        var dirs = [homeDir + "/.local/bin", homeDir + "/.claude/local", "/opt/homebrew/bin", "/usr/local/bin"]
        dirs += (envVar("PATH") ?? "").split(separator: ":").map(String.init)
        return dirs.map { $0 + "/claude" }.first { fm.isExecutableFile(atPath: $0) }
    }

    func refresh() {
        guard !busy, let exe = ModelQuota.claudePath() else { return }
        busy = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let got = ModelQuota.fetch(exe)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.busy = false
                guard let got = got else { return }   // 没拿到：保留上次的数
                if !NSDictionary(dictionary: ["b": got]).isEqual(to: ["b": self.bars]) {
                    self.bars = got
                    log("模型额度：" + got.map { "\($0["label"] ?? "?") 剩 \($0["left"] ?? "?")" }.joined(separator: "，"))
                }
                self.onUpdate?()
            }
        }
    }

    /// 返回 nil = 这次没拿到；[] = 接口答了但没有单个模型的周额度
    static func fetch(_ exe: String) -> [[String: Any]]? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = ["-p", "--safe-mode", "--no-session-persistence", "--strict-mcp-config",
                       "--input-format", "stream-json", "--output-format", "stream-json", "--verbose"]
        var env = ProcessInfo.processInfo.environment
        env["CLAUDIA_STATE_DIR"] = runDir + "/probe-state"   // 万一插件还是跑了，也写不到真的状态目录
        p.environment = env
        try? fm.createDirectory(atPath: runDir, withIntermediateDirectories: true)
        p.currentDirectoryURL = URL(fileURLWithPath: runDir)
        let inPipe = Pipe(), outPipe = Pipe()
        p.standardInput = inPipe; p.standardOutput = outPipe; p.standardError = FileHandle.nullDevice

        var result: [[String: Any]]?
        let done = DispatchSemaphore(value: 0)
        let lock = NSLock()
        var buf = Data(), finished = false
        func finish() { lock.lock(); defer { lock.unlock() }; if !finished { finished = true; done.signal() } }

        outPipe.fileHandleForReading.readabilityHandler = { h in
            let chunk = h.availableData
            if chunk.isEmpty { finish(); return }
            buf.append(chunk)
            while let nl = buf.firstIndex(of: 0x0A) {
                let line = buf.subdata(in: buf.startIndex..<nl)
                buf.removeSubrange(buf.startIndex...nl)
                guard let o = (try? JSONSerialization.jsonObject(with: line)) as? [String: Any],
                      o["type"] as? String == "control_response",
                      let r = o["response"] as? [String: Any], r["request_id"] as? String == "u1" else { continue }
                result = parse(r)
                finish()
            }
        }
        do { try p.run() } catch { log("模型额度：起不了 claude：\(error.localizedDescription)"); return nil }
        let lines = [#"{"type":"control_request","request_id":"i1","request":{"subtype":"initialize"}}"#,
                     #"{"type":"control_request","request_id":"u1","request":{"subtype":"get_usage","includeBehaviors":false}}"#]
        inPipe.fileHandleForWriting.write((lines.joined(separator: "\n") + "\n").data(using: .utf8)!)
        if done.wait(timeout: .now() + 45) == .timedOut { log("模型额度：get_usage 45 秒没回") }
        outPipe.fileHandleForReading.readabilityHandler = nil
        try? inPipe.fileHandleForWriting.close()
        if p.isRunning { p.terminate() }
        return result
    }

    static func parse(_ r: [String: Any]) -> [[String: Any]]? {
        guard r["subtype"] as? String == "success",
              let resp = r["response"] as? [String: Any] else { return nil }
        guard let rl = resp["rate_limits"] as? [String: Any],
              let scoped = rl["model_scoped"] as? [[String: Any]] else { return [] }
        let iso = ISO8601DateFormatter(); iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let iso2 = ISO8601DateFormatter()
        return scoped.compactMap { m in
            guard let name = m["display_name"] as? String, let used = (m["utilization"] as? NSNumber)?.doubleValue else { return nil }
            var b: [String: Any] = ["label": name, "left": max(0, 100 - used.rounded()) / 100]
            if let s = m["resets_at"] as? String, let d = iso.date(from: s) ?? iso2.date(from: s) {
                b["reset"] = Int(d.timeIntervalSince1970.rounded())
            }
            return b
        }
    }

    /// 把模型额度条拼进插件写的额度包（插件那份不动，只在交给网页前合并）
    func merge(_ q: [String: Any]) -> [String: Any] {
        guard !bars.isEmpty else { return q }
        var out = q
        let labels = Set(bars.compactMap { $0["label"] as? String })
        var all = ((q["bars"] as? [[String: Any]]) ?? []).filter { !labels.contains(($0["label"] as? String) ?? "") }
        all += bars
        out["bars"] = all
        let extra = bars.map { b -> String in
            let used = Int((100 - ((b["left"] as? Double) ?? 1) * 100).rounded())
            return "\(b["label"] ?? "") 已用 \(used)%"
        }
        let text = (q["text"] as? String) ?? ""
        out["text"] = ([text].filter { !$0.isEmpty } + extra).joined(separator: " ｜ ")
        if bars.contains(where: { (($0["left"] as? Double) ?? 1) <= 0.1 }) { out["low"] = true }
        return out
    }
}
