package app.k9mail.auth

import net.thunderbird.core.common.oauth.OAuthConfiguration
import net.thunderbird.core.common.oauth.OAuthConfigurationFactory

/**
 * BPMail authentication policy.
 *
 * BPMail is provisioned for BPM-owned mail infrastructure and therefore
 * deliberately does not reuse OAuth client registrations belonging to
 * upstream K-9 Mail / Thunderbird.
 *
 * BPM accounts currently authenticate using the BPM mail server over
 * mandatory TLS transport.
 */
class K9OAuthConfigurationFactory : OAuthConfigurationFactory {
    override fun createConfigurations(): Map<List<String>, OAuthConfiguration> = emptyMap()
}
