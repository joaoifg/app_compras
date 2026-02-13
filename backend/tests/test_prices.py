from app.config import settings

PREFIX = settings.API_V1_STR


class TestCreatePrice:
    """Tests for POST /prices"""

    def test_create_price_success(self, client, test_user, test_product, test_supermarket):
        price_data = {
            "product_id": test_product.id,
            "supermarket_id": test_supermarket.id,
            "price": 12.99,
        }
        response = client.post(f"{PREFIX}/prices/", json=price_data)
        assert response.status_code == 201

        data = response.json()
        assert data["product_id"] == test_product.id
        assert data["supermarket_id"] == test_supermarket.id
        assert data["user_id"] == test_user.id
        assert data["price"] == 12.99
        assert "id" in data
        assert "date" in data

    def test_create_price_missing_fields(self, client, test_user):
        response = client.post(f"{PREFIX}/prices/", json={"price": 10.0})
        assert response.status_code == 422


class TestGetPriceHistory:
    """Tests for GET /prices/product/{id}/history"""

    def test_get_price_history_success(
        self, client, test_user, test_product, test_supermarket
    ):
        # First create a price
        price_data = {
            "product_id": test_product.id,
            "supermarket_id": test_supermarket.id,
            "price": 9.50,
        }
        client.post(f"{PREFIX}/prices/", json=price_data)

        # Then fetch history
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/history",
            params={"city": test_supermarket.city, "days": 30},
        )
        assert response.status_code == 200

        data = response.json()
        assert isinstance(data, list)
        assert len(data) >= 1
        assert data[0]["product_id"] == test_product.id
        assert data[0]["price"] == 9.50

    def test_get_price_history_empty(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/history",
            params={"city": "Sao Paulo", "days": 30},
        )
        assert response.status_code == 200
        assert response.json() == []

    def test_get_price_history_missing_city(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/history"
        )
        assert response.status_code == 422


class TestComparePrices:
    """Tests for GET /prices/product/{id}/compare"""

    def test_compare_prices_success(
        self, client, test_user, test_product, test_supermarket
    ):
        # Create a price
        price_data = {
            "product_id": test_product.id,
            "supermarket_id": test_supermarket.id,
            "price": 15.00,
        }
        client.post(f"{PREFIX}/prices/", json=price_data)

        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/compare",
            params={"city": test_supermarket.city},
        )
        assert response.status_code == 200

        data = response.json()
        assert isinstance(data, list)
        assert len(data) >= 1
        assert data[0]["supermarket"]["id"] == test_supermarket.id
        assert data[0]["price"] == 15.00

    def test_compare_prices_empty(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/compare",
            params={"city": "Sao Paulo"},
        )
        assert response.status_code == 200
        assert response.json() == []

    def test_compare_prices_missing_city(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/compare"
        )
        assert response.status_code == 422


class TestGetLowestPrice:
    """Tests for GET /prices/product/{id}/lowest"""

    def test_get_lowest_price_success(
        self, client, test_user, test_product, test_supermarket
    ):
        # Create prices
        for p in [25.00, 18.50, 20.00]:
            price_data = {
                "product_id": test_product.id,
                "supermarket_id": test_supermarket.id,
                "price": p,
            }
            client.post(f"{PREFIX}/prices/", json=price_data)

        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/lowest",
            params={"city": test_supermarket.city, "days": 7},
        )
        assert response.status_code == 200

        data = response.json()
        assert data["price"] == 18.50
        assert data["supermarket"]["id"] == test_supermarket.id
        assert data["supermarket"]["name"] == test_supermarket.name

    def test_get_lowest_price_not_found(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/lowest",
            params={"city": "Sao Paulo", "days": 7},
        )
        assert response.status_code == 404
        assert response.json()["detail"] == "No prices found"

    def test_get_lowest_price_missing_city(self, client, test_product):
        response = client.get(
            f"{PREFIX}/prices/product/{test_product.id}/lowest"
        )
        assert response.status_code == 422
