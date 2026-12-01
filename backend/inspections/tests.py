from rest_framework.test import APITestCase

from .models import Inspection


class InspectionApiTests(APITestCase):
    collection = "/api/inspections/"
    payload = {
        "station": "Gedung Riset",
        "condition": "check",
        "bottle_count": 0,
        "note": "Aliran air pelan.",
    }

    def test_empty_collection(self):
        response = self.client.get(self.collection)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), [])

    def test_create_then_list_and_retrieve(self):
        response = self.client.post(self.collection, self.payload, format="json")
        self.assertEqual(response.status_code, 201)
        inspection_id = response.json()["id"]
        summary = self.client.get(self.collection).json()
        self.assertEqual(summary, [{
            "id": inspection_id,
            "station": "Gedung Riset",
            "condition": "check",
            "bottle_count": 0,
        }])
        detail = self.client.get(f"{self.collection}{inspection_id}/")
        self.assertEqual(detail.status_code, 200)
        self.assertEqual(detail.json(), {"id": inspection_id, **self.payload})

    def test_invalid_input_leaves_database_empty(self):
        cases = [
            ("station", "   "),
            ("station", "A" * 61),
            ("condition", "unknown"),
            ("bottle_count", -1),
            ("bottle_count", 251),
            ("bottle_count", 2.5),
            ("note", "A" * 141),
        ]
        for field, value in cases:
            with self.subTest(field=field, value=value):
                invalid = {**self.payload, field: value}
                response = self.client.post(self.collection, invalid, format="json")
                self.assertEqual(response.status_code, 400)
                self.assertIn(field, response.json())
        self.assertFalse(Inspection.objects.exists())

    def test_note_can_be_omitted(self):
        payload = {key: value for key, value in self.payload.items() if key != "note"}
        response = self.client.post(self.collection, payload, format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json()["note"], "")

    def test_missing_detail(self):
        self.assertEqual(self.client.get(f"{self.collection}999/").status_code, 404)

    def test_preflight_from_flutter_web(self):
        response = self.client.options(
            self.collection,
            HTTP_ORIGIN="http://127.0.0.1:8080",
            HTTP_ACCESS_CONTROL_REQUEST_METHOD="POST",
            HTTP_ACCESS_CONTROL_REQUEST_HEADERS="content-type",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            response.headers["access-control-allow-origin"],
            "http://127.0.0.1:8080",
        )
        self.assertIn("POST", response.headers["access-control-allow-methods"])
