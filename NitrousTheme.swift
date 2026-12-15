// @ninebot-theme
// id: nitrous_19
// name: NITROUS · No.19
// shortTag: N2O
// subtitle: Don Toliver · 白昼耐力赛
// author: pearlboi
// authorUrl: https://github.com/pearlboi111
// entry: drawNitrousTheme
// reactive: true
// navigation: true
// mapBackdrop: false
// continuousDynamic: true

private let white = rgba(249.0, 249.0, 250.0)
private let alloy = rgba(59.0, 62.0, 66.0)
private let carbon = rgba(22.0, 24.0, 27.0)
private let signalRed = rgba(213.0, 23.0, 35.0)

private func drawEmbeddedReadouts(_ c: DashCanvas, _ x: Double, _ top: Double, _ width: Double, _ availableH: Double, _ s: TelemetrySnapshot) {
    let bms = s.batterySourceKind == BatterySourceKind.smartBMS
    let ctrl = s.telemetrySource == TelemetrySource.externalController
    let power = ctrl || s.vehiclePowerWatts != nil
    if !bms && !power { return }
    let k = dMin(width / 332.0, availableH / 38.0)
    let silver = white
    let chalk = white
    let secondary = rgba(201.0, 204.0, 210.0)
    let both = bms && power
    let end = both ? 321.0 : 157.0
    c.save()
    c.translate(dx: x, dy: top)
    c.scale(sx: k, sy: k)
    c.drawLine(x1: 1.0, y1: 0.0, x2: end, y2: 0.0, color: rgba(85.0, 89.0, 92.0, 0.6), width: 0.85)
    if bms {
        c.drawText(text: "BMS", x: 1.0, y: 10.0, size: 15.0, weight: DashFontWeight.bold, color: silver, align: DashTextAlign.left, kern: 0.45)
        var soc = "—"
        if let percent = s.vehicleBatteryPercent {
            let estimate = s.batteryIsEstimated ? "~" : ""
            soc = estimate + fmt0(toDouble(percent)) + "%"
            for i in 0..<5 {
                let fill = dClamp(toDouble(percent) / 20.0 - toDouble(i), 0.0, 1.0)
                let left = 43.0 + 5.6 * toDouble(i)
                c.fillRect(rect: DashRect(x: left, y: 6.0, width: 3.9, height: 5.2), color: alloy)
                c.fillRect(rect: DashRect(x: left, y: 6.0, width: 3.9 * fill, height: 5.2), color: silver)
            }
        }
        c.drawText(text: soc, x: 0.0, y: 34.0, size: 24.0, weight: DashFontWeight.heavy, color: chalk, align: DashTextAlign.left, skew: 0.12)
        if let volts = s.vehicleBatteryVoltage {
            c.drawText(text: fmt1(volts) + " V", x: 143.0, y: 34.0, size: 16.0, weight: DashFontWeight.semibold, color: secondary, align: DashTextAlign.right)
        }
    }
    if power {
        let left = both ? 174.0 : 1.0
        if both {
            c.drawLine(x1: left - 16.0, y1: 7.0, x2: left - 21.0, y2: 34.0, color: rgba(85.0, 89.0, 92.0, 0.6), width: 1.0)
        }
        let title = ctrl ? "CTRL" : "SYS PWR"
        c.drawText(text: title, x: left, y: 10.0, size: 15.0, weight: DashFontWeight.bold, color: silver, align: DashTextAlign.left, kern: 0.45)
        c.drawText(text: formatPowerCompact(s.vehiclePowerWatts), x: left, y: 34.0, size: 24.0, weight: DashFontWeight.heavy, color: chalk, align: DashTextAlign.left, skew: 0.12)
        if let watts = s.vehiclePowerWatts {
            var mode = "IDLE"
            if watts < 0.0 { mode = "REGEN" } else if watts > 0.0 { mode = "DRIVE" }
            c.drawText(text: mode, x: end, y: 9.0, size: 12.5, weight: DashFontWeight.bold, color: secondary, align: DashTextAlign.right)
            let zero = end - 19.0
            let peak = watts < 0.0 ? dAbs(s.peakRegenWatts) : s.peakPowerWatts
            let amount = dClamp(watts / dMax(1500.0, peak), -1.0, 1.0)
            c.drawLine(x1: zero - 18.0, y1: 34.0, x2: zero + 18.0, y2: 34.0, color: rgba(121.0, 123.0, 125.0), width: 2.0)
            if dAbs(amount) > 0.0 {
                c.drawLine(x1: zero, y1: 34.0, x2: zero + amount * 18.0, y2: 34.0, color: silver, width: 2.8)
            }
            c.drawLine(x1: zero, y1: 30.5, x2: zero, y2: 37.5, color: chalk, width: 0.9)
        }
    }
    c.restore()
}

private func drawRouteTrace(_ c: DashCanvas, _ points: [NavigationMapPoint], _ cy: Double, _ zoom: Double, _ color: DashColor, _ width: Double) {
    if points.count < 2 { return }
    let path = DashPath()
    let first = points[0]
    path.moveTo(100.0 + first.x * zoom, cy + first.y * zoom)
    for i in 1..<points.count {
        let point = points[i]
        path.lineTo(100.0 + point.x * zoom, cy + point.y * zoom)
    }
    c.strokePath(path: path, color: rgba(250.0, 251.0, 251.0, color.a * 0.94), lineWidth: width + 2.8, cap: DashLineCap.round, join: DashLineJoin.round)
    c.strokePath(path: path, color: color, lineWidth: width, cap: DashLineCap.round, join: DashLineJoin.round)
}

private func drawRouteInset(_ c: DashCanvas, _ nav: NavigationHUDState, _ a: Double) {
    let cy = nav.isNorthUp ? 38.0 : 55.0
    let zoom = 0.35
    c.save()
    c.clipRect(rect: DashRect(x: 0.0, y: 0.0, width: 200.0, height: 69.0))
    drawRouteTrace(c, nav.passedPoints, cy, zoom, rgba(163.0, 158.0, 150.0, a), 2.8)
    drawRouteTrace(c, nav.upcomingPoints, cy, zoom, rgba(22.0, 24.0, 27.0, a), 3.8)
    if nav.hasNextTurnPoint {
        let x = 100.0 + nav.nextTurnX * zoom
        let y = cy + nav.nextTurnY * zoom
        c.fillCircle(cx: x, cy: y, radius: 4.0, color: rgba(255.0, 255.0, 255.0, a))
        c.fillCircle(cx: x, cy: y, radius: 2.0, color: rgba(35.0, 30.0, 26.0, a))
    }
    c.fillCircle(cx: 100.0, cy: cy, radius: 6.0, color: rgba(21.0, 18.0, 16.0, a))
    c.fillCircle(cx: 100.0, cy: cy, radius: 4.4, color: rgba(187.0, 33.0, 45.0, a))
    c.restore()
}

private func turnPrompt(_ nav: NavigationHUDState) -> String {
    let meters = nav.nextTurnDistanceMeters
    let distance = navFormatLargeTurnDist(meters)
    let maneuver = nav.maneuver
    // The built-in label maps unknown directions to straight. Avoid inventing a turn.
    if maneuver == NavigationManeuver.unknown {
        return meters >= 2.5 ? distance : ""
    }
    if maneuver == NavigationManeuver.straight {
        return meters >= 2.5 ? "直行 " + distance : "直行"
    }
    var action = navManeuverActionLabel(maneuver)
    if maneuver == NavigationManeuver.slightLeft { action = "向左前方" }
    if maneuver == NavigationManeuver.slightRight { action = "向右前方" }
    if maneuver == NavigationManeuver.roundabout {
        return meters >= 2.5 ? "前方" + distance + "环岛" : "环岛"
    }
    if meters < 2.5 { return action }
    return distance + "后" + action
}

private func drawRouteCard(_ c: DashCanvas, _ stage: ResponsiveStage, _ ctx: DashThemeContext, _ gauge: DashRect) {
    let nav = ctx.effectiveNav
    let a = stage.navSlot.alpha
    if a <= 0.01 || nav.status == NavigationStatus.idle { return }
    // The instrument has the same footprint at every speed.
    let gaugeScale = dMin(gauge.width / 327.0, gauge.height / 184.0)
    let left = gauge.x + 200.0 * gaugeScale
    let right = dMin(gauge.maxX, ctx.screen.width * 0.65)
    let k = dMin(ctx.screen.height / 480.0, (right - left) / 200.0)
    if k <= 0.0 { return }
    let routeX = ctx.screen.width * 0.398
    let cx = dClamp(routeX, left + 92.0 * k, right - 100.0 * k)
    c.save()
    c.clipRect(rect: DashRect(x: left, y: gauge.y, width: right - left, height: gauge.height))
    c.translate(dx: cx - 100.0 * k, dy: gauge.y + 9.0 * k)
    c.scale(sx: k, sy: k)
    let ink = rgba(18.0, 20.0, 22.0, a)
    let shadow = rgba(250.0, 250.0, 250.0, 0.90 * a)
    if nav.status == NavigationStatus.navigating {
        let caption = turnPrompt(nav)
        let road = truncateLabel(nav.nextRoadName, 7)
        let longAction = nav.maneuver == NavigationManeuver.slightLeft || nav.maneuver == NavigationManeuver.slightRight
        let size = nav.nextTurnDistanceMeters >= 10000.0 || longAction ? 17.0 : 21.0
        c.drawText(text: caption, x: 100.0, y: 15.5, size: size, weight: DashFontWeight.heavy, color: shadow, align: DashTextAlign.center, monoDigits: true)
        c.drawText(text: caption, x: 100.0, y: 14.0, size: size, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, monoDigits: true, glowColor: shadow)
        if !road.isEmpty {
            let roadY = caption.isEmpty ? 14.0 : 39.0
            c.drawText(text: road, x: 100.0, y: roadY + 1.0, size: 16.0, weight: DashFontWeight.bold, color: shadow, align: DashTextAlign.center)
            c.drawText(text: road, x: 100.0, y: roadY, size: 16.0, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.center, glowColor: shadow)
        }
        let mapY = road.isEmpty || caption.isEmpty ? 31.0 : 53.0
        if nav.upcomingPoints.count >= 2 {
            c.save()
            c.translate(dx: 0.0, dy: mapY)
            drawRouteInset(c, nav, a)
            c.restore()
        } else if caption.isEmpty && road.isEmpty {
            c.drawText(text: "暂无路线", x: 100.0, y: 34.0, size: 16.0, weight: DashFontWeight.semibold, color: ink, align: DashTextAlign.center, glowColor: shadow)
        }
    } else {
        var label = "导航异常"
        if nav.status == NavigationStatus.planning { label = "规划中" }
        if nav.status == NavigationStatus.rerouting { label = "重算路线" }
        if nav.status == NavigationStatus.arrived { label = "已到达" }
        c.drawText(text: label, x: 100.0, y: 46.0, size: 21.0, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.center, glowColor: shadow)
    }
    c.restore()
}

// Each bar is cut diagonally at the ends so the joints stay open on a small TFT.
private func drawDisplayBar(_ c: DashCanvas, _ x: Double, _ y: Double, _ length: Double, _ vertical: Bool, _ lit: Bool) {
    let path = DashPath()
    let tip = 4.6
    if vertical {
        path.moveTo(x, y)
        path.lineTo(x + tip, y + tip)
        path.lineTo(x + tip, y + length - tip)
        path.lineTo(x, y + length)
        path.lineTo(x - tip, y + length - tip)
        path.lineTo(x - tip, y + tip)
    } else {
        path.moveTo(x, y)
        path.lineTo(x + tip, y - tip)
        path.lineTo(x + length - tip, y - tip)
        path.lineTo(x + length, y)
        path.lineTo(x + length - tip, y + tip)
        path.lineTo(x + tip, y + tip)
    }
    path.close()
    c.fillPath(path: path, color: lit ? white : rgba(40.0, 43.0, 46.0))
}

private func drawDisplayDigit(_ c: DashCanvas, _ digit: Int, _ x: Double) {
    // Coordinates describe the centre lines of a 46 by 84 cell.
    drawDisplayBar(c, x + 2.0, 72.0, 42.0, false, digit != 1 && digit != 4)
    drawDisplayBar(c, x + 46.0, 74.0, 38.0, true, digit != 5 && digit != 6)
    drawDisplayBar(c, x + 46.0, 116.0, 38.0, true, digit != 2)
    drawDisplayBar(c, x + 2.0, 156.0, 42.0, false, digit != 1 && digit != 4 && digit != 7)
    drawDisplayBar(c, x, 116.0, 38.0, true, digit == 0 || digit == 2 || digit == 6 || digit == 8)
    drawDisplayBar(c, x, 74.0, 38.0, true, digit == 0 || digit == 4 || digit == 5 || digit == 6 || digit == 8 || digit == 9)
    drawDisplayBar(c, x + 2.0, 114.0, 42.0, false, digit != 0 && digit != 1 && digit != 7)
}

private func drawTimingBoard(_ c: DashCanvas, _ gauge: DashRect, _ s: TelemetrySnapshot, _ fx: ReactiveThemeState) {
    let k = dMin(gauge.width / 327.0, gauge.height / 184.0)
    c.save()
    c.translate(dx: gauge.x + 4.0 * k, dy: gauge.midY - 92.0 * k)
    c.scale(sx: k, sy: k)
    c.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 194.0, height: 184.0), color: carbon)
    let badge = DashPath()
    badge.moveTo(0.0, 0.0)
    badge.lineTo(46.0, 0.0)
    badge.lineTo(38.0, 33.0)
    badge.lineTo(0.0, 33.0)
    badge.close()
    c.fillPath(path: badge, color: signalRed)
    c.drawText(text: "19", x: 20.0, y: 17.0, size: 24.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center, skew: 0.16)
    c.drawText(text: "NITROUS", x: 53.0, y: 17.0, size: 26.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.left, skew: 0.18, kern: 0.5)
    // The lit length tracks speed. Light travels in the direction of power flow.
    let recovery = fx.loadRegenFrac > 0.01
    let phase = recovery ? 1.0 - fx.railPulsePhase : fx.railPulsePhase
    for i in 0..<16 {
        let x = 9.0 + toDouble(i) * 11.6
        let position = toDouble(i) / 16.0
        let gain = dClamp((fx.speedFrac - position) * 16.0, 0.0, 1.0)
        let crest = dMax(0.0, 1.0 - dAbs(phase * fx.speedFrac - position) * 7.0)
        let tint = recovery ? rgba(121.0, 224.0, 242.0) : (i < 7 ? white : rgba(254.0, 47.0, 57.0))
        c.drawLine(x1: x, y1: 54.0, x2: x + 3.0, y2: 42.0, color: alloy, width: 8.0, cap: DashLineCap.butt)
        if gain > 0.0 {
            c.drawLine(x1: x, y1: 54.0, x2: x + 3.0, y2: 42.0, color: rgba(tint.r, tint.g, tint.b, gain * (0.66 + 0.34 * crest)), width: 8.0, cap: DashLineCap.butt)
        }
    }
    let speed = iMax(0, roundInt(s.speedKmh))
    if speed < 1000 {
        if speed >= 100 {
            drawDisplayDigit(c, speed / 100, 13.0)
        }
        if speed >= 10 {
            drawDisplayDigit(c, (speed / 10) % 10, 73.0)
        }
        drawDisplayDigit(c, speed % 10, 133.0)
    } else {
        c.drawText(text: fmt0(toDouble(speed)), x: 182.0, y: 117.0, size: 54.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.right, monoDigits: true)
    }
    c.drawText(text: "DON TOLIVER", x: 11.0, y: 173.0, size: 9.5, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left, kern: 1.35)
    c.drawText(text: "KM/H", x: 181.0, y: 173.0, size: 12.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.right, kern: 0.8)
    c.restore()
}

// Use two unused per-renderer rheostat channels as the speed reference and blue mix.
// Read them before beginReactiveThemeFrame refreshes the built-in visual channels.
private func updateDeceleration(_ fx: ReactiveThemeState, _ speed: Double, _ reference: Double, _ previous: Double) -> Double {
    if fx.didSnap {
        fx.rheoSliderPos = speed / 1024.0
        fx.rheoW3 = 0.0
        return 0.0
    }
    let drop = reference - speed
    let target = smoothstep(dClamp((drop - 0.23) / 0.50, 0.0, 1.0))
    let response = target > previous ? 0.11 : 0.24
    let blue = reactiveExpEase(previous, target, fx.dt, response)
    // Track rising speed quickly and let falling speed lead the reference.
    let tau = drop > 0.0 ? 0.38 : 0.055
    fx.rheoSliderPos = reactiveExpEase(reference, speed, fx.dt, tau) / 1024.0
    fx.rheoW3 = blue
    return blue
}

// The lamp positions and road plane are in coordinates of the 1672 x 941 artwork.
private func drawTrackLights(_ c: DashCanvas, _ fx: ReactiveThemeState, _ blue: Double) {
    let speed = fx.speedFrac
    let brightness = dClamp(0.28 + speed * 0.57 + fx.loadOutFrac * 0.18, 0.0, 1.0)
    let lamp = rgba(255.0, 255.0, 255.0)
    for side in 0..<2 {
        let x = side == 0 ? 1206.0 : 1537.0
        let y = side == 0 ? 792.0 : 800.0
        let size = side == 0 ? 1.0 : 0.70
        c.save()
        c.translate(dx: x, dy: y)
        c.scale(sx: size, sy: 1.0)
        for i in 0..<6 {
            let radius = 31.0 + 11.0 * toDouble(i)
            c.fillCircle(cx: 0.0, cy: 0.0, radius: radius, color: withAlpha(lamp, 0.094 * brightness))
        }
        let reach = 54.0 + 63.0 * brightness
        c.drawLine(x1: -reach, y1: 0.0, x2: reach, y2: 0.0, color: withAlpha(lamp, 0.23 * brightness), width: 6.0)
        c.drawLine(x1: -reach, y1: 0.0, x2: reach, y2: 0.0, color: withAlpha(lamp, 0.72 * brightness), width: 2.8)
        for i in 0..<3 {
            let row = toDouble(i) - 1.0
            for j in 0..<2 {
                let ledX = (toDouble(j) - 0.5) * 25.0 + row * 5.0
                c.fillCircle(cx: ledX, cy: row * 23.0, radius: 9.5, color: withAlpha(lamp, 0.50 * brightness))
                c.fillCircle(cx: ledX, cy: row * 23.0, radius: 6.0, color: withAlpha(lamp, 0.94))
            }
        }
        c.restore()
    }
    if speed < 0.005 { return }
    let roadTint = mixColor(rgba(255.0, 25.0, 29.0), rgba(0.0, 150.0, 255.0), blue)
    for i in 0..<9 {
        let phase = dRem(fx.warpPhase + toDouble(i) * 0.381966, 1.0)
        let x = 1070.0 - 532.0 * phase
        let y = 901.0 + toDouble(i % 4) * 9.0
        let length = 36.0 + speed * (96.0 + 23.0 * toDouble(i % 3))
        let opacity = dSin(phase * 3.14159) * speed * 0.95
        let tint = i % 3 == 0 ? withAlpha(roadTint, opacity) : rgba(255.0, 255.0, 255.0, opacity)
        c.drawLine(x1: x, y1: y, x2: x - length, y2: y - length * 0.035, color: tint, width: 2.0 + toDouble(i % 3))
    }
}

private func drawPowerRail(_ c: DashCanvas, _ width: Double, _ y: Double, _ k: Double, _ fx: ReactiveThemeState) {
    let regen = fx.loadRegenFrac > 0.01
    let amount = regen ? fx.loadRegenFrac : fx.loadOutFrac
    let phase = regen ? 1.0 - fx.railPulsePhase : fx.railPulsePhase
    let length = width * dClamp(amount, 0.0, 1.0)
    let start = regen ? width - length : 0.0
    c.fillRect(rect: DashRect(x: 0.0, y: y, width: width, height: 4.0 * k), color: alloy)
    if length < k { return }
    let ink = regen ? rgba(121.0, 224.0, 242.0) : signalRed
    c.fillRect(rect: DashRect(x: start, y: y, width: length, height: 4.0 * k), color: ink)
    let sweep = dMin(length, 20.0 * k)
    c.fillRect(rect: DashRect(x: start + (length - sweep) * phase, y: y, width: sweep, height: 4.0 * k), color: white)
}

private func drawSpeedComparison(_ c: DashCanvas, _ slot: DashRect, _ unit: Double, _ s: TelemetrySnapshot, _ fx: ReactiveThemeState) {
    let k = dMin(unit, dMin(slot.width / 110.0, slot.height / 225.0))
    if k <= 0.0 { return }
    let height = slot.height / k
    let silver = rgba(225.0, 227.0, 229.0)
    let red = rgba(251.0, 74.0, 83.0)
    c.save()
    c.translate(dx: slot.midX - 55.0 * k, dy: slot.y)
    c.scale(sx: k, sy: k)
    c.drawText(text: "19", x: 5.0, y: 14.0, size: 24.0, weight: DashFontWeight.heavy, color: silver, align: DashTextAlign.left, skew: 0.13)
    c.drawText(text: "KM/H", x: 105.0, y: 15.0, size: 12.0, weight: DashFontWeight.bold, color: silver, align: DashTextAlign.right, kern: 0.7)
    c.drawLine(x1: 4.0, y1: 30.0, x2: 106.0, y2: 30.0, color: alloy, width: 1.0)

    let base = dMax(40.0, s.maxScaleKmh)
    let limit = dMax(base, dMax(s.speedKmh, dMax(s.avgSpeedKmh, s.maxSpeedKmh)))
    let top = 50.0
    let bottom = height - 15.0
    let span = bottom - top
    let peakY = bottom - span * dClamp(s.maxSpeedKmh / limit, 0.0, 1.0)
    let meanY = bottom - span * dClamp(s.avgSpeedKmh / limit, 0.0, 1.0)
    let smoothSpeed = fx.speedFrac * base + dMax(0.0, s.speedKmh - base)
    let liveY = bottom - span * dClamp(smoothSpeed / limit, 0.0, 1.0)
    c.drawText(text: fmt0(limit), x: 4.0, y: top - 9.0, size: 10.0, weight: DashFontWeight.semibold, color: silver, align: DashTextAlign.left)
    c.drawText(text: "0", x: 4.0, y: bottom + 8.0, size: 10.0, weight: DashFontWeight.semibold, color: silver, align: DashTextAlign.left)
    for i in 0..<21 {
        let y = bottom - span * toDouble(i) / 20.0
        let major = i % 5 == 0
        let end = major ? 23.0 : 16.0
        let color = y >= liveY ? silver : alloy
        c.drawLine(x1: 9.0, y1: y, x2: end, y2: y, color: color, width: major ? 2.2 : 1.3)
    }
    c.fillRect(rect: DashRect(x: 4.0, y: top, width: 2.5, height: span), color: alloy)
    c.fillRect(rect: DashRect(x: 4.0, y: liveY, width: 2.5, height: bottom - liveY), color: silver)
    c.fillCircle(cx: 5.25, cy: liveY, radius: 3.5, color: white)

    // Keep labels apart while their leaders continue to point at the exact values.
    let split = dClamp((peakY + meanY) * 0.5, top + 33.0, bottom - 31.0)
    let peakCenter = dClamp(peakY, top + 8.0, split - 24.0)
    let meanCenter = dClamp(meanY, split + 24.0, bottom - 8.0)
    c.drawLine(x1: 22.0, y1: peakY, x2: 33.0, y2: peakCenter, color: red, width: 1.2)
    c.drawLine(x1: 21.0, y1: meanY, x2: 33.0, y2: meanCenter, color: silver, width: 1.2)
    c.drawLine(x1: 8.0, y1: meanY, x2: 21.0, y2: meanY, color: white, width: 3.0)
    let marker = DashPath()
    marker.moveTo(16.0, peakY)
    marker.lineTo(24.0, peakY - 4.5)
    marker.lineTo(24.0, peakY + 4.5)
    marker.close()
    c.fillPath(path: marker, color: red)

    let plate = DashPath()
    plate.moveTo(32.0, peakCenter - 23.0)
    plate.lineTo(110.0, peakCenter - 23.0)
    plate.lineTo(105.0, peakCenter + 21.0)
    plate.lineTo(32.0, peakCenter + 21.0)
    plate.close()
    c.fillPath(path: plate, color: silver)
    c.fillRect(rect: DashRect(x: 32.0, y: peakCenter - 23.0, width: 3.0, height: 44.0), color: signalRed)
    c.drawText(text: "峰值", x: 39.0, y: peakCenter - 12.0, size: 12.0, weight: DashFontWeight.bold, color: carbon, align: DashTextAlign.left)
    let peakSize = s.maxSpeedKmh >= 999.95 ? 17.0 : (s.maxSpeedKmh >= 99.95 ? 21.0 : 25.0)
    c.drawText(text: fmt1(s.maxSpeedKmh), x: 39.0, y: peakCenter + 7.0, size: peakSize, weight: DashFontWeight.heavy, color: carbon, align: DashTextAlign.left, skew: 0.10, monoDigits: true)
    // Only the small lamp breathes as live speed enters the top five percent of the trip peak.
    if s.maxSpeedKmh > 0.0 && s.speedKmh > 0.0 {
        let near = dClamp((s.speedKmh / s.maxSpeedKmh - 0.95) / 0.05, 0.0, 1.0)
        let wave = 0.5 + 0.5 * dCos(dRem(fx.lastStamp, 1.6) * 3.92699082)
        c.fillCircle(cx: 96.0, cy: peakCenter - 12.0, radius: 4.0, color: rgba(195.0, 28.0, 44.0, near * (0.25 + 0.75 * wave)))
    }
    c.drawText(text: "均速", x: 37.0, y: meanCenter - 11.0, size: 12.5, weight: DashFontWeight.bold, color: silver, align: DashTextAlign.left)
    let meanSize = s.avgSpeedKmh >= 999.95 ? 17.0 : (s.avgSpeedKmh >= 99.95 ? 21.0 : 25.0)
    c.drawText(text: fmt1(s.avgSpeedKmh), x: 37.0, y: meanCenter + 9.0, size: meanSize, weight: DashFontWeight.semibold, color: white, align: DashTextAlign.left, monoDigits: true)
    c.restore()
}

private func drawStintStrip(_ c: DashCanvas, _ trip: DashRect, _ end: Double, _ unit: Double, _ s: TelemetrySnapshot) {
    let scale = dMin(unit, dMin((end - trip.x) / 760.0, trip.height / 74.0))
    if scale <= 0.0 { return }
    let width = (end - trip.x) / scale
    let split = width * 0.355
    let silver = rgba(225.0, 227.0, 229.0)
    c.save()
    c.translate(dx: trip.x, dy: trip.midY - 36.0 * scale)
    c.scale(sx: scale, sy: scale)

    // The mileage plate ends in a diagonal cut like a printed pit-board insert.
    let plate = DashPath()
    plate.moveTo(0.0, 1.0)
    plate.lineTo(split, 1.0)
    plate.lineTo(split - 20.0, 71.0)
    plate.lineTo(0.0, 71.0)
    plate.close()
    c.fillPath(path: plate, color: silver)
    c.fillRect(rect: DashRect(x: 0.0, y: 1.0, width: 5.0, height: 70.0), color: signalRed)
    c.drawText(text: "本程", x: 16.0, y: 16.0, size: 14.0, weight: DashFontWeight.bold, color: carbon, align: DashTextAlign.left)
    let km = s.displayedTripDistanceKm
    let kmSize = km >= 10000.0 ? 31.0 : 40.0
    c.drawText(text: fmt1(km), x: 15.0, y: 46.0, size: kmSize, weight: DashFontWeight.heavy, color: carbon, align: DashTextAlign.left, skew: 0.12, monoDigits: true)
    c.drawText(text: "KM", x: split - 31.0, y: 49.0, size: 16.0, weight: DashFontWeight.bold, color: alloy, align: DashTextAlign.right, kern: 0.8)
    // Ten ticks measure tenths of the current kilometre.
    let tenth = roundInt(dMax(0.0, km) * 10.0) % 10
    for i in 0..<10 {
        let x = split - 106.0 + toDouble(i) * 7.4
        let tint = i < tenth ? signalRed : rgba(156.0, 160.0, 164.0)
        c.drawLine(x1: x, y1: 21.0, x2: x + 2.0, y2: 13.0, color: tint, width: 3.5)
    }

    // The seconds hand uses trip telemetry, including while the vehicle is stationary.
    let dialX = split + 28.0
    let dialY = 39.0
    c.fillCircle(cx: dialX, cy: dialY, radius: 19.0, color: silver)
    c.fillCircle(cx: dialX, cy: dialY, radius: 16.5, color: carbon)
    c.fillRect(rect: DashRect(x: dialX - 4.0, y: dialY - 25.0, width: 8.0, height: 4.0), color: silver)
    for i in 0..<12 {
        let a = toDouble(i) * 0.52359878
        let inner = i % 3 == 0 ? 12.0 : 14.0
        c.drawLine(x1: dialX + inner * dSin(a), y1: dialY - inner * dCos(a), x2: dialX + 15.5 * dSin(a), y2: dialY - 15.5 * dCos(a), color: silver, width: 1.2)
    }
    let angle = dRem(s.tripDurationSec, 60.0) * 0.10471976
    c.drawLine(x1: dialX, y1: dialY, x2: dialX + 14.0 * dSin(angle), y2: dialY - 14.0 * dCos(angle), color: rgba(255.0, 77.0, 84.0), width: 2.8)
    c.fillCircle(cx: dialX, cy: dialY, radius: 2.0, color: white)
    let timeX = dialX + 33.0
    c.drawText(text: "本程用时", x: timeX, y: 15.0, size: 14.0, weight: DashFontWeight.semibold, color: silver, align: DashTextAlign.left)
    c.drawText(text: s.formattedDuration, x: timeX, y: 46.0, size: 37.0, weight: DashFontWeight.semibold, color: white, align: DashTextAlign.left, monoDigits: true)
    c.drawLine(x1: split + 4.0, y1: 70.0, x2: width, y2: 70.0, color: alloy, width: 1.0)

    let flagX = width - 32.0
    for row in 0..<2 {
        for col in 0..<6 {
            if (row + col) % 2 == 0 {
                c.fillRect(rect: DashRect(x: flagX + 5.0 * toDouble(col), y: 15.0 + 5.0 * toDouble(row), width: 5.0, height: 5.0), color: silver)
            }
        }
    }
    c.drawText(text: "ENDURANCE", x: width, y: 46.0, size: 16.0, weight: DashFontWeight.heavy, color: silver, align: DashTextAlign.right, skew: 0.12, kern: 1.0)
    c.restore()
}

private func drawBreathPose(_ c: DashCanvas, _ pose: Int, _ alpha: Double) {
    if pose <= 0 || alpha <= 0.001 { return }
    let index = pose - 1
    let x = 634.0 - toDouble(index % 2) * 880.0
    let y = -6.0 - 656.0 * toDouble(floorInt(toDouble(index) / 2.0))
    c.drawImage(name: "breath", cx: x, cy: y, width: 1760.0, height: 1968.0, anchorX: 0.0, anchorY: 0.0, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: alpha, additive: false)
}

private func drawPortraitMotion(_ c: DashCanvas, _ now: Double, _ blue: Double) {
    // A shorter inhale, followed by a slower release. Pose zero is the base layer.
    let cycle = dRem(now, 4.4)
    let phase = cycle < 1.8 ? cycle / 1.8 : (4.4 - cycle) / 2.6
    let lift = 0.5 - 0.5 * dCos(phase * 3.14159265)
    let frame = lift * 6.0
    let lower = floorInt(frame)
    c.save()
    c.clipRect(rect: DashRect(x: 646.0, y: 0.0, width: 858.0, height: 634.0))
    drawBreathPose(c, lower, 1.0)
    if lower < 6 { drawBreathPose(c, lower + 1, frame - toDouble(lower)) }
    c.restore()

    if blue > 0.003 {
        // Align the blue light mask with the nearest breathing pose and skip the atlas gutters.
        let pose = roundInt(frame)
        let sx = 1152.0 / 496.0
        let sy = 704.0 / 300.0
        let maskX = 352.0 - (2.0 + toDouble(pose % 4) * 500.0) * sx
        let maskY = -(2.0 + toDouble(pose / 4) * 304.0) * sy
        c.save()
        c.clipRect(rect: DashRect(x: 352.0, y: 0.0, width: 1152.0, height: 704.0))
        c.drawImage(name: "cooling", cx: maskX, cy: maskY, width: 2000.0 * sx, height: 608.0 * sy, anchorX: 0.0, anchorY: 0.0, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: blue, additive: false)
        c.restore()
    }

    // Offset the eyelids with the head. Stagger the intervals between blinks.
    let t = dRem(now, 22.0)
    var elapsed = t - 1.45
    if t >= 7.55 { elapsed = t - 7.55 }
    if t >= 12.55 { elapsed = t - 12.55 }
    if t >= 18.55 { elapsed = t - 18.55 }
    if elapsed < 0.0 || elapsed >= 0.48 { return }
    let closure = dClamp(dMin(elapsed / 0.155, (0.48 - elapsed) / 0.245), 0.0, 1.0)
    let pose = closure * 3.0
    let x = 920.0 + 2.5 * lift
    let y = 128.0 - 8.8 * lift
    c.save()
    c.clipRect(rect: DashRect(x: x, y: y, width: 304.0, height: 176.0))
    // The atlas contains three progressively lower lids. Fade the next one over the previous pose.
    for i in 0..<3 {
        let amount = dClamp(pose - toDouble(i), 0.0, 1.0)
        if amount > 0.0 && pose < toDouble(i) + 2.0 {
            c.drawImage(name: "eyelids", cx: x, cy: y - toDouble(i) * 176.0, width: 304.0, height: 528.0, anchorX: 0.0, anchorY: 0.0, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: amount, additive: false)
        }
    }
    c.restore()
}

private func drawLivery(_ c: DashCanvas, _ fx: ReactiveThemeState, _ blue: Double) {
    // Trace the two red fields in the original 1504 x 846 print, clear of the hood and wing.
    let fields = DashPath()
    fields.moveTo(582.0, 558.0)
    fields.lineTo(913.0, 113.0)
    fields.lineTo(920.0, 232.0)
    fields.lineTo(945.0, 297.0)
    fields.lineTo(982.0, 370.0)
    fields.lineTo(882.0, 485.0)
    fields.lineTo(751.0, 516.0)
    fields.lineTo(650.0, 563.0)
    fields.close()
    fields.moveTo(1297.0, 0.0)
    fields.lineTo(1504.0, 0.0)
    fields.lineTo(1504.0, 25.0)
    fields.lineTo(1360.0, 218.0)
    fields.lineTo(1354.0, 129.0)
    fields.lineTo(1331.0, 66.0)
    fields.close()
    c.save()
    c.clipPath(path: fields, evenOdd: false)
    // The speed channel is smoothed by NinebotDash, so deceleration also eases the highlights out.
    let speed = dClamp(fx.speedFrac, 0.0, 1.0)
    let push = speed * speed * (3.0 - 2.0 * speed)
    let sweep = dRem(fx.lastStamp, 2.8) / 2.8
    let bed = mixColor(rgba(108.0, 0.0, 20.0), rgba(0.0, 14.0, 94.0), blue)
    let sheen = mixColor(rgba(255.0, 114.0, 84.0), rgba(64.0, 202.0, 255.0), blue)
    let halo = mixColor(rgba(255.0, 34.0, 14.0), rgba(0.0, 147.0, 255.0), blue)
    let edge = mixColor(rgba(255.0, 136.0, 90.0), rgba(71.0, 228.0, 255.0), blue)
    let core = mixColor(rgba(255.0, 249.0, 233.0), rgba(222.0, 254.0, 255.0), blue)
    c.fillRect(rect: DashRect(x: 575.0, y: 0.0, width: 929.0, height: 570.0), color: withAlpha(bed, 0.08 + 0.38 * push))
    for bank in 0..<2 {
        let right = bank == 1
        let length = right ? 360.0 : 665.0
        let originX = right ? 1260.0 : 562.0
        let originY = right ? 265.0 : 610.0

        // A soft crosswise reflection passes between the fast, parallel trails.
        let at = dRem(sweep + toDouble(bank) * 0.36, 1.0) * (length + 260.0) - 130.0
        let u = originX + 0.60 * at
        let v = originY - 0.80 * at
        for j in 0..<9 {
            let width = (238.0 - toDouble(j) * 26.0) * (0.68 + 0.32 * push)
            c.drawLine(x1: u - 62.0, y1: v - 46.5, x2: u + 208.0, y2: v + 156.0, color: withAlpha(sheen, 0.043 + 0.065 * push), width: width, cap: DashLineCap.butt)
        }
        // Let the tips exit the clipped area before wrapping the host's continuous phase.
        for i in 0..<8 {
            let lane = toDouble(i)
            let offset = lane * (right ? 19.0 : 23.0) + 5.0
            let pulse = dRem(fx.warpPhase + lane * 0.381966 + toDouble(bank) * 0.19, 1.0)
            let strong = i % 3 == 1
            let trail = (strong ? 114.0 : 70.0) + (strong ? 305.0 : 190.0) * push
            let pos = pulse * (length + trail)
            let x = originX + 0.6 * pos + offset * 0.8
            let y = originY - 0.8 * pos + offset * 0.6
            let width = strong ? 3.0 + 10.0 * push : 1.8 + 3.8 * push
            let strength = (0.26 + 0.74 * speed) * (strong ? 1.0 : 0.83)
            // The streaks follow the background hue.
            let endX = x - 0.60 * trail
            let endY = y + 0.80 * trail
            c.drawLine(x1: x, y1: y, x2: endX, y2: endY, color: withAlpha(halo, 0.64 * strength), width: width * 3.2, cap: DashLineCap.butt)
            let streak = DashPath()
            streak.moveTo(x + 0.80 * width, y + 0.60 * width)
            streak.lineTo(x - 0.80 * width, y - 0.60 * width)
            streak.lineTo(endX, endY)
            streak.close()
            c.fillPath(path: streak, color: withAlpha(edge, strength))
            c.drawLine(x1: x, y1: y, x2: x - trail * 0.31, y2: y + trail * 0.41333, color: withAlpha(core, strength), width: width * 0.85, cap: DashLineCap.butt)
        }
    }
    c.restore()
}

func drawNitrousTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, snapshot: TelemetrySnapshot) {
    let reference = reactiveFX.rheoSliderPos * 1024.0
    let previousBlue = reactiveFX.rheoW3
    let ctx = beginReactiveThemeFrame(themeKey: "nitrous_19", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: snapshot)
    let blue = updateDeceleration(reactiveFX, dMax(0.0, snapshot.speedKmh), reference, previousBlue)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let w = ctx.screen.width
    let h = ctx.screen.height
    let pad = mWx(ctx.metrics, 18.0)
    let up = stage.upperFreeRect
    let trip = stage.lowerLeftSlot.rect
    let railTop = trip.y
    let unit = dMin(w / 848.0, h / 480.0)
    let photoEnd = w - 121.0 * unit
    canvas.save()
    canvas.clipRect(rect: DashRect(x: 0.0, y: 0.0, width: photoEnd, height: railTop))
    canvas.drawImage(name: "pitlane", cx: 0.0, cy: 0.0, width: photoEnd, height: railTop, anchorX: 0.0, anchorY: 0.0, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 1.0, additive: false)
    canvas.save()
    canvas.scale(sx: photoEnd / 1504.0, sy: railTop / 846.0)
    drawPortraitMotion(canvas, reactiveFX.lastStamp, blue)
    drawLivery(canvas, reactiveFX, blue)
    canvas.restore()
    canvas.save()
    canvas.scale(sx: photoEnd / 1672.0, sy: railTop / 941.0)
    drawTrackLights(canvas, reactiveFX, blue)
    canvas.restore()
    canvas.restore()
    canvas.fillRect(rect: DashRect(x: photoEnd, y: 0.0, width: w - photoEnd, height: railTop), color: carbon)
    canvas.drawLine(x1: photoEnd + 2.0 * unit, y1: 0.0, x2: photoEnd + 2.0 * unit, y2: railTop, color: rgba(66.0, 69.0, 72.0), width: unit)
    let g = DashRect(x: up.x + pad, y: up.y, width: dMax(80.0, up.width - 2.0 * pad), height: up.height)
    let scale = dMin(g.width / 327.0, g.height / 184.0)
    let panelX = g.x + 4.0 * scale
    let panelTop = g.midY + 91.0 * scale
    let panelWidth = 194.0 * scale
    let panelH = railTop - panelTop
    let power = snapshot.vehiclePowerWatts != nil || snapshot.telemetrySource == TelemetrySource.externalController
    let instruments = power || snapshot.batterySourceKind == BatterySourceKind.smartBMS
    if instruments {
        canvas.fillRect(rect: DashRect(x: panelX, y: panelTop, width: panelWidth, height: panelH * 0.81), color: carbon)
    }
    drawTimingBoard(canvas, g, snapshot, reactiveFX)
    drawRouteCard(canvas, stage, ctx, g)
    canvas.save()
    canvas.translate(dx: panelX + 9.0 * scale, dy: panelTop)
    let inner = panelWidth - 18.0 * scale
    drawEmbeddedReadouts(canvas, 0.0, panelH * 0.14, inner, panelH * 0.44, snapshot)
    if power { drawPowerRail(canvas, inner, panelH * 0.63, scale, reactiveFX) }
    canvas.restore()

    let statsTop = ctx.screen.topInset + 3.0 * unit
    let stats = DashRect(x: photoEnd + 3.0 * unit, y: statsTop, width: w - photoEnd - 6.0 * unit, height: railTop - statsTop - 5.0 * unit)
    drawSpeedComparison(canvas, stats, unit, snapshot, reactiveFX)

    canvas.fillRect(rect: DashRect(x: 0.0, y: railTop, width: w, height: h - railTop), color: carbon)
    drawStintStrip(canvas, trip, stage.lowerRightSlot.rect.maxX, unit, snapshot)
}
