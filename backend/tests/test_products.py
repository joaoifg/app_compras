from app.config import settings

PREFIX = settings.API_V1_STR


class TestCreateProduct:
    """Tests for POST /products"""

    def test_create_product_success(self, client, test_user):
        product_data = {
            "name": "Feijao Preto 1kg",
            "barcode": "7899999999999",
            "brand": "Marca A",
            "category": "Graos",
        }
        response = client.post(f"{PREFIX}/products/", json=product_data)
        assert response.status_code == 201

        data = response.json()
        assert data["name"] == "Feijao Preto 1kg"
        assert data["barcode"] == "7899999999999"
        assert data["brand"] == "Marca A"
        assert data["category"] == "Graos"
        assert "id" in data
        assert "created_at" in data

    def test_create_product_duplicate_barcode_returns_existing(self, client, test_user):
        """Creating a product with an existing barcode should return the existing product."""
        product_data = {
            "name": "Feijao Preto 1kg",
            "barcode": "7890000000001",
            "brand": "Marca A",
            "category": "Graos",
        }
        response1 = client.post(f"{PREFIX}/products/", json=product_data)
        assert response1.status_code == 201
        first_id = response1.json()["id"]

        # Post again with same barcode
        response2 = client.post(f"{PREFIX}/products/", json=product_data)
        assert response2.status_code == 200 or response2.status_code == 201
        assert response2.json()["id"] == first_id

    def test_create_product_without_optional_fields(self, client, test_user):
        product_data = {
            "name": "Produto Simples",
            "barcode": "1111111111111",
        }
        response = client.post(f"{PREFIX}/products/", json=product_data)
        assert response.status_code == 201

        data = response.json()
        assert data["name"] == "Produto Simples"
        assert data["brand"] is None
        assert data["category"] is None

    def test_create_product_missing_required_fields(self, client, test_user):
        response = client.post(f"{PREFIX}/products/", json={"name": "Only Name"})
        assert response.status_code == 422


class TestGetProductByBarcode:
    """Tests for GET /products/barcode/{barcode}"""

    def test_get_product_by_barcode_success(self, client, test_product):
        response = client.get(f"{PREFIX}/products/barcode/{test_product.barcode}")
        assert response.status_code == 200

        data = response.json()
        assert data["id"] == test_product.id
        assert data["barcode"] == test_product.barcode
        assert data["name"] == test_product.name

    def test_get_product_by_barcode_not_found(self, client):
        response = client.get(f"{PREFIX}/products/barcode/0000000000000")
        assert response.status_code == 404
        assert response.json()["detail"] == "Product not found"


class TestSearchProducts:
    """Tests for GET /products/search"""

    def test_search_products_success(self, client, test_product):
        response = client.get(f"{PREFIX}/products/search", params={"query": "Arroz"})
        assert response.status_code == 200

        data = response.json()
        assert isinstance(data, list)
        assert len(data) >= 1
        assert data[0]["name"] == test_product.name

    def test_search_products_no_results(self, client, test_product):
        response = client.get(
            f"{PREFIX}/products/search", params={"query": "ProdutoInexistente"}
        )
        assert response.status_code == 200
        assert response.json() == []

    def test_search_products_query_too_short(self, client):
        response = client.get(f"{PREFIX}/products/search", params={"query": "A"})
        assert response.status_code == 422

    def test_search_products_with_limit(self, client, test_product):
        response = client.get(
            f"{PREFIX}/products/search", params={"query": "Arroz", "limit": 1}
        )
        assert response.status_code == 200
        assert len(response.json()) <= 1


class TestGetProduct:
    """Tests for GET /products/{id}"""

    def test_get_product_success(self, client, test_product):
        response = client.get(f"{PREFIX}/products/{test_product.id}")
        assert response.status_code == 200

        data = response.json()
        assert data["id"] == test_product.id
        assert data["name"] == test_product.name
        assert data["barcode"] == test_product.barcode

    def test_get_product_not_found(self, client):
        response = client.get(f"{PREFIX}/products/nonexistent-id")
        assert response.status_code == 404
        assert response.json()["detail"] == "Product not found"
