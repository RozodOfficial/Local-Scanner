import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import local_scanner


class WindowsCompatibilityTests(unittest.TestCase):
    def test_windows_ping_uses_windows_arguments(self):
        completed = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout="Reply from 192.168.1.10: bytes=32 time=4ms TTL=128",
            stderr="",
        )
        with patch.object(local_scanner.platform, "system", return_value="Windows"), \
                patch.object(local_scanner, "run_command", return_value=completed) as run:
            responded, ping_time, ttl = local_scanner.ping_info("192.168.1.10")

        self.assertTrue(responded)
        self.assertEqual(ping_time, "4 ms")
        self.assertEqual(ttl, "128")
        run.assert_called_once_with(
            ["ping", "-n", "1", "-w", "700", "192.168.1.10"]
        )

    def test_windows_mac_lookup_reads_arp_output(self):
        completed = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout="  192.168.1.10          aa-bb-cc-dd-ee-ff     dynamic",
            stderr="",
        )
        with patch.object(local_scanner.platform, "system", return_value="Windows"), \
                patch.object(local_scanner, "run_command", return_value=completed):
            mac = local_scanner.get_mac("192.168.1.10")

        self.assertEqual(mac, "AA:BB:CC:DD:EE:FF")

    def test_windows_hostname_uses_nbtstat(self):
        completed = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout="  OFFICE-PC             <00>  UNIQUE",
            stderr="",
        )
        with patch.object(local_scanner.platform, "system", return_value="Windows"), \
                patch.object(local_scanner.socket, "gethostbyaddr",
                              side_effect=OSError), \
                patch.object(local_scanner, "run_command", return_value=completed):
            hostname = local_scanner.discover_hostname("192.168.1.10")

        self.assertEqual(hostname, "OFFICE-PC")

    def test_vendor_database_supports_ieee_format(self):
        with tempfile.TemporaryDirectory() as directory:
            oui_path = Path(directory) / "oui.txt"
            oui_path.write_text(
                "AA-BB-CC   (hex)        Example Networks\n",
                encoding="utf-8",
            )
            with patch.object(local_scanner, "APP_DIR", directory):
                vendors = local_scanner.load_vendor_database()

        self.assertEqual(vendors["AABBCC"], "Example Networks")

    def test_vendor_database_supports_ma_m_and_ma_s_prefixes(self):
        with tempfile.TemporaryDirectory() as directory:
            oui_path = Path(directory) / "oui.txt"
            oui_path.write_text(
                "AABBCC   (base 16) Example MA-L\n"
                "AABBCCD  (base 16) Example MA-M\n"
                "AABBCCDDE (base 16) Example MA-S\n",
                encoding="utf-8",
            )
            with patch.object(local_scanner, "APP_DIR", directory):
                vendors = local_scanner.load_vendor_database()

        self.assertEqual(vendors["AABBCC"], "Example MA-L")
        self.assertEqual(vendors["AABBCCD"], "Example MA-M")
        self.assertEqual(vendors["AABBCCDDE"], "Example MA-S")


if __name__ == "__main__":
    unittest.main()
