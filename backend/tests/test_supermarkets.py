from app.config import settings

PREFIX = settings.API_V1_STR


class TestCreateSupermarket:
    """Tests for POST /supermarkets"""

    def test_create_supermarket_success(self, client, test_user):
        supermarket_data = {
            "name": "Supermercado Novo",
            "city": "Curitiba",
            "latitude": -25.4284,
            "longitude": -49.2733,
        }
        response = client.post(f"{PREFIX}/supermarkets/", json=supermarket_data)
        assert response.status_code == 201

        data = response.json()
        assert data["name"] == "Supermercado Novo"
        assert data["city"] == "Curitiba"
        assert data["latitude"] == -25.4284
        assert data["longitude"] == -49.2733
        assert "id" in data

    def test_create_supermarket_duplicate_returns_existing(self, client, test_user):
        supermarket_data = {
            "name": "Supermercado Duplicado",
            "city": "Curitiba",
        }
        response1 = client.post(f"{PREFIX}/supermarkets/", json=supermarket_data)
        assert response1.status_code == 201
        first_id = response1.json()["id"]

        # Post same name + city again
        response2 = client.post(f"{PREFIX}/supermarkets/", json=supermarket_data)
        assert response2.status_code == 200 or response2.status_code == 201
        assert response2.json()["id"] == first_id

    def test_create_supermarket_without_coordinates(self, client, test_user):
        supermarket_data = {
            "name": "Mercadinho Simples",
            "city": "Salvador",
        }
        response = client.post(f"{PREFIX}/supermarkets/", json=supermarket_data)
        assert response.status_code == 201

        data = response.json()
        assert data["latitude"] is None
        assert data["longitude"] is None

    def test_create_supermarket_missing_required_fields(self, client, test_user):
        response = client.post(f"{PREFIX}/supermarkets/", json={"name": "Only Name"})
        assert response.status_code == 422


class TestListSupermarkets:
    """Tests for GET /supermarkets"""

    def test_list_supermarkets_success(self, client, test_supermarket):
        response = client.get(
            f"{PREFIX}/supermarkets/", params={"city": test_supermarket.city}
        )
        assert response.status_code == 200

        data = response.json()
        assert isinstance(data, list)
        assert len(data) >= 1
        assert data[0]["city"] == test_supermarket.city

    def test_list_supermarkets_empty_city(self, client):
        response = client.get(
            f"{PREFIX}/supermarkets/", params={"city": "CidadeInexistente"}
        )
        assert response.status_code == 200
        assert response.json() == []

    def test_list_supermarkets_missing_city(self, client):
        response = client.get(f"{PREFIX}/supermarkets/")
        assert response.status_code == 422


class TestGetSupermarket:
    """Tests for GET /supermarkets/{id}"""

    def test_get_supermarket_success(self, client, test_supermarket):
        response = client.get(f"{PREFIX}/supermarkets/{test_supermarket.id}")
        assert response.status_code == 200

        data = response.json()
        assert data["id"] == test_supermarket.id
        assert data["name"] == test_supermarket.name
        assert data["city"] == test_supermarket.city

    def test_get_supermarket_not_found(self, client):
        response = client.get(f"{PREFIX}/supermarkets/nonexistent-id")
        assert response.status_code == 404
        assert response.json()["detail"] == "Supermarket not found"
