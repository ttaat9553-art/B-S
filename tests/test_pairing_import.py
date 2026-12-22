import plistlib
import unittest

from baristore.pairing.identity import HostIdentity, PairingRecord, Peer


class PairingImport(unittest.TestCase):
    def test_import_accepts_complete_remote_pairing_file(self):
        host = HostIdentity.generate()
        record = PairingRecord(host, Peer())
        self.assertIsNotNone(PairingRecord.from_import_bytes(record.remote_only_xml()))

    def test_import_rejects_missing_or_invalid_host_secrets(self):
        host = HostIdentity.generate()
        original = host.base_dict()
        for key in ("private_key", "public_key", "alt_irk"):
            bad = dict(original)
            bad.pop(key)
            self.assertIsNone(PairingRecord.from_import_bytes(plistlib.dumps(bad)))
        bad = dict(original)
        bad["public_key"] = bytes(32)
        self.assertIsNone(PairingRecord.from_import_bytes(plistlib.dumps(bad)))


if __name__ == "__main__":
    unittest.main()
