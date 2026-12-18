"""Codespaces helpers: forwarded-port origins and the opt-in DEV_DATABASE_URL.

These guard the development settings used inside GitHub Codespaces. They must
be exact (no wildcards) and inert everywhere else.
"""

from unittest import TestCase

from django.core.exceptions import ImproperlyConfigured

from config.settings.codespaces import (
    codespaces_forwarded_origins,
    codespaces_forwarded_hosts,
    database_from_url,
)

CODESPACE_ENV = {
    'CODESPACES': 'true',
    'CODESPACE_NAME': 'jolly-space-abc123',
    'GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN': 'app.github.dev',
}


class ForwardedOriginTests(TestCase):
    def test_outside_codespaces_nothing_is_trusted(self):
        self.assertEqual(codespaces_forwarded_origins({}), [])
        self.assertEqual(codespaces_forwarded_hosts({}), [])

    def test_codespaces_flag_without_a_name_trusts_nothing(self):
        self.assertEqual(codespaces_forwarded_origins({'CODESPACES': 'true'}), [])

    def test_a_name_without_the_codespaces_flag_trusts_nothing(self):
        self.assertEqual(codespaces_forwarded_origins({'CODESPACE_NAME': 'x'}), [])

    def test_origins_are_exact_https_urls_for_the_dev_ports(self):
        origins = codespaces_forwarded_origins(CODESPACE_ENV)
        self.assertIn('https://jolly-space-abc123-5173.app.github.dev', origins)
        self.assertIn('https://jolly-space-abc123-8000.app.github.dev', origins)
        self.assertTrue(all(o.startswith('https://jolly-space-abc123-') for o in origins))
        self.assertFalse(any('*' in o for o in origins))

    def test_hosts_cover_only_the_backend_port(self):
        self.assertEqual(
            codespaces_forwarded_hosts(CODESPACE_ENV),
            ['jolly-space-abc123-8000.app.github.dev'],
        )

    def test_a_custom_forwarding_domain_is_used(self):
        env = {**CODESPACE_ENV, 'GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN': 'preview.app.github.dev'}
        self.assertIn(
            'https://jolly-space-abc123-5173.preview.app.github.dev',
            codespaces_forwarded_origins(env),
        )

    def test_a_malformed_name_is_refused_not_trusted(self):
        for bad in ('evil.example.com/x', 'a b', 'name;rm', ''):
            env = {**CODESPACE_ENV, 'CODESPACE_NAME': bad}
            self.assertEqual(codespaces_forwarded_origins(env), [], bad)
            self.assertEqual(codespaces_forwarded_hosts(env), [], bad)

    def test_a_malformed_domain_is_refused_not_trusted(self):
        env = {**CODESPACE_ENV, 'GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN': 'evil.com/'}
        self.assertEqual(codespaces_forwarded_origins(env), [])

    def test_input_environment_is_not_modified(self):
        env = dict(CODESPACE_ENV)
        codespaces_forwarded_origins(env)
        self.assertEqual(env, CODESPACE_ENV)


class DatabaseFromUrlTests(TestCase):
    def test_unset_means_no_override(self):
        self.assertIsNone(database_from_url(None))
        self.assertIsNone(database_from_url(''))

    def test_postgres_url_becomes_a_django_database(self):
        config = database_from_url('postgres://hms_dev:p%40ss@postgres:5432/hms_dev')
        self.assertEqual(
            config,
            {
                'ENGINE': 'django.db.backends.postgresql',
                'NAME': 'hms_dev',
                'USER': 'hms_dev',
                'PASSWORD': 'p@ss',
                'HOST': 'postgres',
                'PORT': 5432,
            },
        )

    def test_postgresql_scheme_and_default_port(self):
        config = database_from_url('postgresql://u:p@db/name')
        self.assertEqual(config['PORT'], 5432)
        self.assertEqual(config['HOST'], 'db')

    def test_other_schemes_are_refused(self):
        for url in ('mysql://u:p@h/db', 'sqlite:///x.db', 'not a url'):
            with self.assertRaises(ImproperlyConfigured, msg=url):
                database_from_url(url)

    def test_missing_database_name_is_refused(self):
        with self.assertRaises(ImproperlyConfigured):
            database_from_url('postgres://u:p@h:5432/')

    def test_error_text_never_contains_the_password(self):
        with self.assertRaises(ImproperlyConfigured) as raised:
            database_from_url('mysql://u:topsecret@h/db')
        self.assertNotIn('topsecret', str(raised.exception))
