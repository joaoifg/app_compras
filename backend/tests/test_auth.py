from app.config import settings

PREFIX = settings.API_V1_STR


class TestGetMe:
    """Tests for GET /auth/me"""

    def test_get_me_success(self, client, test_user):
        response = client.get(f"{PREFIX}/auth/me")
        assert response.status_code == 200

        data = response.json()
        assert data["id"] == test_user.id
        assert data["email"] == test_user.email
        assert data["name"] == test_user.name
        assert data["city"] == test_user.city
        assert data["cpf"] == test_user.cpf
        assert data["is_active"] is True

    def test_get_me_contains_required_fields(self, client, test_user):
        response = client.get(f"{PREFIX}/auth/me")
        assert response.status_code == 200

        data = response.json()
        required_fields = ["id", "email", "name", "city", "is_active", "created_at"]
        for field in required_fields:
            assert field in data, f"Missing field: {field}"


class TestUpdateMe:
    """Tests for PUT /auth/me"""

    def test_update_me_success(self, client, test_user):
        update_data = {
            "email": "testuser@example.com",
            "name": "Updated Name",
            "city": "Rio de Janeiro",
            "cpf": "98765432100",
        }
        response = client.put(f"{PREFIX}/auth/me", json=update_data)
        assert response.status_code == 200

        data = response.json()
        assert data["name"] == "Updated Name"
        assert data["city"] == "Rio de Janeiro"
        assert data["cpf"] == "98765432100"

    def test_update_me_partial_fields(self, client, test_user):
        """Update only name and city, keeping other fields."""
        update_data = {
            "email": "testuser@example.com",
            "name": "New Name",
            "city": "Belo Horizonte",
        }
        response = client.put(f"{PREFIX}/auth/me", json=update_data)
        assert response.status_code == 200

        data = response.json()
        assert data["name"] == "New Name"
        assert data["city"] == "Belo Horizonte"

    def test_update_me_invalid_payload(self, client, test_user):
        """Sending an empty body should fail validation."""
        response = client.put(f"{PREFIX}/auth/me", json={})
        assert response.status_code == 422
