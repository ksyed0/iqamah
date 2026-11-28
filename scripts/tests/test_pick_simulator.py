"""Tests for scripts/pick_simulator.py (Task 17 fix round). Run: python3 -m unittest discover scripts/tests"""
import importlib.util
import pathlib
import unittest

SCRIPTS = pathlib.Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("pick_simulator", SCRIPTS / "pick_simulator.py")
pick_simulator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pick_simulator)

RT = "com.apple.CoreSimulator.SimRuntime."
DEVICES = {"devices": {
    RT + "iOS-18-6": [{"name": "iPad Pro 11-inch (M4)", "udid": "OLD", "isAvailable": True}],
    RT + "iOS-26-2": [{"name": "iPad Pro 11-inch (M5)", "udid": "NEW", "isAvailable": True},
                      {"name": "iPad mini (A17 Pro)", "udid": "MINI", "isAvailable": True}],
    RT + "iOS-26-10": [{"name": "iPad Pro 11-inch (M5)", "udid": "DEAD", "isAvailable": False}],
    RT + "watchOS-11-5": [{"name": "Apple Watch Series 10 (46mm)", "udid": "W11", "isAvailable": True}],
    RT + "watchOS-26-0": [{"name": "Apple Watch Series 11 (46mm)", "udid": "W26", "isAvailable": True}],
}}


class PickSimulatorTests(unittest.TestCase):
    def test_newest_runtime_wins(self):
        self.assertEqual(pick_simulator.pick(DEVICES, "iOS", r"^iPad Pro 11"), "NEW")

    def test_unavailable_devices_are_ignored(self):
        self.assertNotEqual(pick_simulator.pick(DEVICES, "iOS", r"^iPad Pro 11"), "DEAD")

    def test_versions_compare_numerically(self):
        self.assertEqual(pick_simulator.runtime_version(RT + "iOS-26-10", "iOS"), (26, 10))
        self.assertGreater(pick_simulator.runtime_version(RT + "iOS-26-10", "iOS"),
                           pick_simulator.runtime_version(RT + "iOS-26-2", "iOS"))

    def test_platform_and_model_filter(self):
        self.assertEqual(pick_simulator.pick(DEVICES, "watchOS", "."), "W26")
        self.assertEqual(pick_simulator.pick(DEVICES, "iOS", r"^iPad mini"), "MINI")
        self.assertIsNone(pick_simulator.pick(DEVICES, "iOS", r"^iPhone"))
        self.assertIsNone(pick_simulator.runtime_version(RT + "watchOS-26-0", "iOS"))


if __name__ == "__main__":
    unittest.main()
