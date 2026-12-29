package ai.antigem.app

import ai.antigem.data.receiver.TermuxOpenActivity as CoreOpenActivity

/** Legacy shims for intents written for upstream AntiGem's ai.antigem.app.Termux{Url,}OpenActivity. */
class TermuxOpenActivity : CoreOpenActivity()
class TermuxUrlOpenActivity : CoreOpenActivity()
