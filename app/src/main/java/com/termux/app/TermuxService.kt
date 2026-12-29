package com.termux.app

import ai.antigem.data.service.AntiGemService

/**
 * Direct com.termux.app.TermuxService implementation for shell commands
 * (e.g., termux-wake-lock, termux-wake-unlock) targeting explicit component com.termux.app.TermuxService.
 */
class TermuxService : AntiGemService()
