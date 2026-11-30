import AppKit
import Foundation

var failures = 0

func check(_ condition: Bool, _ name: String) {
    print(condition ? "ok   \(name)" : "FAIL \(name)")
    if !condition { failures += 1 }
}

// Version comparison
check(UpdateService.isNewer("1.3", than: "1.2"), "versão 1.3 > 1.2")
check(UpdateService.isNewer("1.10", than: "1.9"), "versão 1.10 > 1.9")
check(!UpdateService.isNewer("2.0.0", than: "2.0"), "versão 2.0.0 == 2.0")
check(UpdateService.isNewer("v2.1", than: "2.0"), "tag v2.1 > 2.0")

// Rate formatting
check(RateFormatting.rate(0) == "0 B/s", "formato 0 B/s")
check(RateFormatting.rate(999).hasSuffix("B/s"), "formato B/s")
check(RateFormatting.rate(1_500).hasSuffix("KB/s"), "formato KB/s")
check(RateFormatting.rate(1_500_000).hasSuffix("MB/s"), "formato MB/s")
check(RateFormatting.rate(2_500_000_000).hasSuffix("GB/s"), "formato GB/s")
check(RateFormatting.compact(0) == "0B", "compacto 0B")
check(RateFormatting.compact(15_000).hasSuffix("K"), "compacto K")
check(RateFormatting.compact(1_500_000).hasSuffix("M"), "compacto M")

// Sensor names and aggregation
let cpu1 = SensorSample(name: "PMU tdie3", celsius: 42, group: .cpu)
let cpu2 = SensorSample(name: "PMU tdie4", celsius: 48, group: .cpu)
let nand = SensorSample(name: "NAND CH0 temp", celsius: 25, group: .storage)
let dev = SensorSample(name: "PMU tdev1", celsius: 38, group: .other)
check(cpu1.displayName == "CPU · die 3", "nome humano CPU")
check(nand.displayName == "SSD · NAND CH0", "nome humano SSD")
check(dev.displayName == "Placa · sensor 1", "nome humano placa")

let snapshot = TemperatureSnapshot(samples: [cpu1, cpu2, nand, dev], date: Date())
check(snapshot.cpuMax == 48, "CPU máxima")
check(snapshot.storageMax == 25, "SSD máxima")
check(snapshot.otherMax == 38, "Outros máxima")
check(snapshot.systemMax == 48, "Sistema máxima")
check(snapshot.cpuAverage == 45, "CPU média")

// Sensor grouping
check(SensorGroup.group(for: "PMU tdie0") == .cpu, "grupo tdie → CPU")
check(SensorGroup.group(for: "PMU TP0s") == .cpu, "grupo TP → CPU")
check(SensorGroup.group(for: "NAND CH0 temp") == .storage, "grupo NAND → SSD")
check(SensorGroup.group(for: "PMU tdev1") == .other, "grupo tdev → outros")

// Fixed capsule widths
check(StatusCapsuleImage.networkTextWidth > 0, "largura rede fixa")
check(StatusCapsuleImage.diskTextWidth > 0, "largura discos fixa")
check(StatusCapsuleImage.temperatureTextWidth > 0, "largura temperatura fixa")
check(StatusCapsuleImage.networkCompactTextWidth > 0, "largura rede compacta")
check(StatusCapsuleImage.diskCompactTextWidth > 0, "largura discos compacta")
check(StatusCapsuleImage.networkCompactTextWidth < StatusCapsuleImage.networkTextWidth, "compacto mais estreito")

// Window placement
let windowSize = NSSize(width: 460, height: 572)
let notched = NSRect(x: 0, y: 0, width: 3456, height: 2192)
let notchedOrigin = FanWindowController.windowOrigin(
    visibleFrame: notched,
    notchLeft: 1628,
    isBuiltIn: true,
    windowSize: windowSize
)
check(notchedOrigin.x == 1156, "janela 12 px à esquerda do notch")
check(notchedOrigin.y == 1608, "janela 12 px abaixo do topo")

let external = NSRect(x: 0, y: 0, width: 2560, height: 1410)
let externalOrigin = FanWindowController.windowOrigin(
    visibleFrame: external,
    notchLeft: nil,
    isBuiltIn: false,
    windowSize: windowSize
)
check(externalOrigin.x == 1050, "janela centrada em ecrã externo")

// History
let history = MetricsHistory(retention: 900, maxSamples: 3)
let now = Date()
let old = HistorySample(date: now.addingTimeInterval(-1000), cpuMax: 40, systemMax: 41, download: 1, upload: 2, diskRead: 3, diskWrite: 4, cpuLoad: 5)
let s1 = HistorySample(date: now.addingTimeInterval(-20), cpuMax: 42, systemMax: 43, download: 1000, upload: 2000, diskRead: 3000, diskWrite: 4000, cpuLoad: 10)
let s2 = HistorySample(date: now.addingTimeInterval(-10), cpuMax: 44, systemMax: 45, download: 1100, upload: 2100, diskRead: 3100, diskWrite: 4100, cpuLoad: 12)
let s3 = HistorySample(date: now, cpuMax: 46, systemMax: 47, download: 1200, upload: 2200, diskRead: 3200, diskWrite: 4200, cpuLoad: 14)
history.append(old)
history.append(s1)
history.append(s2)
history.append(s3)
check(history.samples.count == 3, "histórico limita amostras")
check(history.samples.first?.cpuMax == 42, "histórico remove antigas")
let csv = history.csv()
check(csv.hasPrefix("timestamp,"), "CSV cabeçalho")
check(csv.split(separator: "\n").count == 4, "CSV linhas")
check(csv.contains("42.00"), "CSV valores")

// Alerts quiet hours
check(AlertManager.isQuiet(hour: 23, start: 23, end: 8), "silêncio às 23h")
check(AlertManager.isQuiet(hour: 3, start: 23, end: 8), "silêncio às 3h")
check(!AlertManager.isQuiet(hour: 8, start: 23, end: 8), "fim do silêncio às 8h")
check(!AlertManager.isQuiet(hour: 12, start: 23, end: 8), "sem silêncio ao meio-dia")
check(AlertManager.isQuiet(hour: 10, start: 9, end: 12), "silêncio no intervalo diurno")

// Bar presets
check(BarPreset.minimum.flags.temperature && !BarPreset.minimum.flags.network, "preset mínimo")
check(BarPreset.temperatures.flags.temperature && BarPreset.temperatures.flags.battery && !BarPreset.temperatures.flags.cpu, "preset temperaturas")
check(BarPreset.network.flags.network && !BarPreset.network.flags.temperature, "preset rede")
check(BarPreset.energy.flags.cpu && BarPreset.energy.flags.ram && !BarPreset.energy.flags.temperature, "preset energia")
check(BarPreset.all.flags.temperature && BarPreset.all.flags.ram && BarPreset.all.flags.disk, "preset tudo")

// Battery and power bar
check(StatusCapsuleImage.batteryTextWidth > 0, "largura da bateria fixa")
check(StatusCapsuleImage.usageTextWidth > 0, "largura do uso fixa")
check(UsageStyle.cpuSymbol == "cpu", "símbolo CPU")
check(UsageStyle.ramSymbol == "memorychip", "símbolo RAM")
check(StatusCapsuleImage.powerTextWidth > 0, "largura do consumo fixa")
check(PowerStyle.text(9.3).hasSuffix("W"), "texto de consumo")
check(BatteryStyle.symbolName(percentage: 5, charging: false) == "battery.0", "bateria 0%")
check(BatteryStyle.symbolName(percentage: 30, charging: false) == "battery.25", "bateria 25%")
check(BatteryStyle.symbolName(percentage: 55, charging: false) == "battery.50", "bateria 50%")
check(BatteryStyle.symbolName(percentage: 80, charging: false) == "battery.75", "bateria 75%")
check(BatteryStyle.symbolName(percentage: 100, charging: false) == "battery.100", "bateria 100%")
check(StatusCapsuleImage.batterySymbolWidth > 0, "largura fixa do símbolo da bateria")
check(BatteryStyle.color(percentage: 80, charging: false) != BatteryStyle.color(percentage: 10, charging: false), "cor da bateria por nível")

// Fan profiles
check(FanProfile.silent.start == 70 && FanProfile.silent.full == 100, "perfil silencioso")
check(FanProfile.balanced.start == 55 && FanProfile.balanced.full == 90, "perfil equilibrado")
check(FanProfile.performance.start == 45 && FanProfile.performance.full == 80, "perfil desempenho")
check(FanProfile.matching(start: 55, full: 90) == .balanced, "deteção de perfil")

// Fan curve
let curveMin = FanCurve.target(temperature: 40, start: 55, full: 90, minRPM: 1100, maxRPM: 3500)
let curveStart = FanCurve.target(temperature: 55, start: 55, full: 90, minRPM: 1100, maxRPM: 3500)
let curveMid = FanCurve.target(temperature: 72.5, start: 55, full: 90, minRPM: 1100, maxRPM: 3500)
let curveFull = FanCurve.target(temperature: 95, start: 55, full: 90, minRPM: 1100, maxRPM: 3500)
check(curveMin == 1100, "curva abaixo do início")
check(curveStart == 1100, "curva no início")
check(curveMid > 2200 && curveMid < 2400, "curva a meio")
check(curveFull == 3500, "curva no máximo")
let normalized = FanCurve.normalizedSettings(start: 90, full: 60)
check(normalized.start == 90 && normalized.full > normalized.start, "curva normaliza limites")

// Disk labels
check(DiskKind.sdCard.label == "Cartão SD", "etiqueta cartão SD")
check(DiskKind.usb.label == "USB", "etiqueta USB")
check(DiskKind.internalDisk.label == "SSD interno", "etiqueta SSD interno")

print("")
if failures == 0 {
    print("Todos os testes passaram.")
    exit(0)
} else {
    print("\(failures) teste(s) falharam.")
    exit(1)
}
