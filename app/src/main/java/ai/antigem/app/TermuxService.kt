package ai.antigem.app

import ai.antigem.data.service.AntiGemService

/**
 * Legacy shim for the upstream AntiGem Full environment: its termux-tools scripts still name
 * ai.antigem/ai.antigem.app.TermuxService. TermuxRelocation rewrites the package part (before the /) and keeps this
 * class name; fresh Termux packages use com.termux.app.TermuxService instead.
 */
class TermuxService : AntiGemService()
