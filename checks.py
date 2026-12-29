"""Inspect URL registrations without importing Django or opening SQLite."""
import ast
import unittest
from pathlib import Path


class Routes(unittest.TestCase):
    def test_shop(self):
        module = ast.parse(Path("backend/shop_app/urls.py").read_text(encoding="utf-8"))
        routes = [node.args[0].value for node in ast.walk(module)
                  if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute)
                  and node.func.attr == "register" and node.args
                  and isinstance(node.args[0], ast.Constant)]
        self.assertEqual(len(routes), len(set(routes)))
        self.assertTrue({"categories", "products", "cart", "orders"}.issubset(routes))


if __name__ == "__main__":
    unittest.main()
