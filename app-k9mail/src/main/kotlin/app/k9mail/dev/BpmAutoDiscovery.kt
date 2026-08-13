package app.k9mail.dev

import app.k9mail.autodiscovery.api.AuthenticationType
import app.k9mail.autodiscovery.api.AutoDiscovery
import app.k9mail.autodiscovery.api.AutoDiscoveryResult
import app.k9mail.autodiscovery.api.AutoDiscoveryRunnable
import app.k9mail.autodiscovery.api.ConnectionSecurity
import app.k9mail.autodiscovery.api.ImapServerSettings
import app.k9mail.autodiscovery.api.SmtpServerSettings
import net.thunderbird.core.common.mail.EmailAddress
import net.thunderbird.core.common.net.toHostname
import net.thunderbird.core.common.net.toPort

internal class BpmAutoDiscovery : AutoDiscovery {

    override fun initDiscovery(email: EmailAddress): List<AutoDiscoveryRunnable> {
        if (email.domain.normalized != BPM_DOMAIN) {
            return emptyList()
        }

        return listOf(
            AutoDiscoveryRunnable {
                AutoDiscoveryResult.Settings(
                    incomingServerSettings = ImapServerSettings(
                        hostname = BPM_MAIL_HOST.toHostname(),
                        port = IMAP_TLS_PORT.toPort(),
                        connectionSecurity = ConnectionSecurity.TLS,
                        authenticationTypes = listOf(
                            AuthenticationType.PasswordCleartext,
                        ),
                        username = email.address,
                    ),
                    outgoingServerSettings = SmtpServerSettings(
                        hostname = BPM_MAIL_HOST.toHostname(),
                        port = SMTP_TLS_PORT.toPort(),
                        connectionSecurity = ConnectionSecurity.TLS,
                        authenticationTypes = listOf(
                            AuthenticationType.PasswordCleartext,
                        ),
                        username = email.address,
                    ),
                    isTrusted = true,
                    source = "bpmail://builtin/bpm.ba",
                )
            },
        )
    }

    private companion object {
        const val BPM_DOMAIN = "bpm.ba"
        const val BPM_MAIL_HOST = "mail.bpm.ba"
        const val IMAP_TLS_PORT = 993
        const val SMTP_TLS_PORT = 465
    }
}
