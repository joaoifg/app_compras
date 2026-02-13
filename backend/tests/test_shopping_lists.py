from app.config import settings

PREFIX = settings.API_V1_STR


class TestCreateShoppingList:
    """Tests for POST /shopping-lists"""

    def test_create_shopping_list_success(self, client, test_user):
        response = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Compras da Semana"}
        )
        assert response.status_code == 201

        data = response.json()
        assert data["name"] == "Compras da Semana"
        assert data["user_id"] == test_user.id
        assert data["items"] == []
        assert "id" in data
        assert "created_at" in data
        assert "updated_at" in data

    def test_create_shopping_list_missing_name(self, client, test_user):
        response = client.post(f"{PREFIX}/shopping-lists/", json={})
        assert response.status_code == 422


class TestListShoppingLists:
    """Tests for GET /shopping-lists"""

    def test_list_shopping_lists_success(self, client, test_user):
        # Create two lists
        client.post(f"{PREFIX}/shopping-lists/", json={"name": "Lista 1"})
        client.post(f"{PREFIX}/shopping-lists/", json={"name": "Lista 2"})

        response = client.get(f"{PREFIX}/shopping-lists/")
        assert response.status_code == 200

        data = response.json()
        assert isinstance(data, list)
        assert len(data) == 2

    def test_list_shopping_lists_empty(self, client, test_user):
        response = client.get(f"{PREFIX}/shopping-lists/")
        assert response.status_code == 200
        assert response.json() == []


class TestGetShoppingList:
    """Tests for GET /shopping-lists/{id}"""

    def test_get_shopping_list_success(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Minha Lista"}
        )
        list_id = create_resp.json()["id"]

        response = client.get(f"{PREFIX}/shopping-lists/{list_id}")
        assert response.status_code == 200

        data = response.json()
        assert data["id"] == list_id
        assert data["name"] == "Minha Lista"

    def test_get_shopping_list_not_found(self, client, test_user):
        response = client.get(f"{PREFIX}/shopping-lists/nonexistent-id")
        assert response.status_code == 404


class TestUpdateShoppingList:
    """Tests for PUT /shopping-lists/{id}"""

    def test_update_shopping_list_success(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Nome Original"}
        )
        list_id = create_resp.json()["id"]

        response = client.put(
            f"{PREFIX}/shopping-lists/{list_id}", json={"name": "Nome Atualizado"}
        )
        assert response.status_code == 200

        data = response.json()
        assert data["name"] == "Nome Atualizado"

    def test_update_shopping_list_not_found(self, client, test_user):
        response = client.put(
            f"{PREFIX}/shopping-lists/nonexistent-id", json={"name": "Novo Nome"}
        )
        assert response.status_code == 404


class TestDeleteShoppingList:
    """Tests for DELETE /shopping-lists/{id}"""

    def test_delete_shopping_list_success(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Para Deletar"}
        )
        list_id = create_resp.json()["id"]

        response = client.delete(f"{PREFIX}/shopping-lists/{list_id}")
        assert response.status_code == 204

        # Confirm it's gone
        get_resp = client.get(f"{PREFIX}/shopping-lists/{list_id}")
        assert get_resp.status_code == 404

    def test_delete_shopping_list_not_found(self, client, test_user):
        response = client.delete(f"{PREFIX}/shopping-lists/nonexistent-id")
        assert response.status_code == 404


class TestAddItemToList:
    """Tests for POST /shopping-lists/{id}/items"""

    def test_add_item_success(self, client, test_user, test_product):
        # Create a list
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Lista com Itens"}
        )
        list_id = create_resp.json()["id"]

        item_data = {
            "product_id": test_product.id,
            "quantity": 2,
            "price": 10.50,
        }
        response = client.post(
            f"{PREFIX}/shopping-lists/{list_id}/items", json=item_data
        )
        assert response.status_code == 201

        data = response.json()
        assert data["product_id"] == test_product.id
        assert data["product_name"] == test_product.name
        assert data["quantity"] == 2
        assert data["is_checked"] is False
        assert data["price"] == 10.50
        assert "id" in data

    def test_add_item_to_nonexistent_list(self, client, test_user, test_product):
        item_data = {
            "product_id": test_product.id,
            "quantity": 1,
        }
        response = client.post(
            f"{PREFIX}/shopping-lists/nonexistent-id/items", json=item_data
        )
        assert response.status_code == 404

    def test_add_item_nonexistent_product(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Lista Teste"}
        )
        list_id = create_resp.json()["id"]

        item_data = {
            "product_id": "nonexistent-product-id",
            "quantity": 1,
        }
        response = client.post(
            f"{PREFIX}/shopping-lists/{list_id}/items", json=item_data
        )
        assert response.status_code == 404


class TestToggleItem:
    """Tests for PUT /shopping-lists/{id}/items/{item_id}/toggle"""

    def test_toggle_item_success(self, client, test_user, test_product):
        # Create list and add item
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Toggle Test"}
        )
        list_id = create_resp.json()["id"]

        item_resp = client.post(
            f"{PREFIX}/shopping-lists/{list_id}/items",
            json={"product_id": test_product.id, "quantity": 1},
        )
        item_id = item_resp.json()["id"]

        # Toggle: should go from False -> True
        response = client.put(
            f"{PREFIX}/shopping-lists/{list_id}/items/{item_id}/toggle"
        )
        assert response.status_code == 200

        data = response.json()
        assert data["is_checked"] is True

        # Toggle again: should go from True -> False
        response2 = client.put(
            f"{PREFIX}/shopping-lists/{list_id}/items/{item_id}/toggle"
        )
        assert response2.status_code == 200
        assert response2.json()["is_checked"] is False

    def test_toggle_item_not_found(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Toggle Not Found"}
        )
        list_id = create_resp.json()["id"]

        response = client.put(
            f"{PREFIX}/shopping-lists/{list_id}/items/nonexistent-item/toggle"
        )
        assert response.status_code == 404


class TestDeleteItem:
    """Tests for DELETE /shopping-lists/{id}/items/{item_id}"""

    def test_delete_item_success(self, client, test_user, test_product):
        # Create list and add item
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Delete Item Test"}
        )
        list_id = create_resp.json()["id"]

        item_resp = client.post(
            f"{PREFIX}/shopping-lists/{list_id}/items",
            json={"product_id": test_product.id, "quantity": 3, "price": 5.00},
        )
        item_id = item_resp.json()["id"]

        # Delete the item
        response = client.delete(
            f"{PREFIX}/shopping-lists/{list_id}/items/{item_id}"
        )
        assert response.status_code == 204

        # Verify item is gone by fetching the list
        list_resp = client.get(f"{PREFIX}/shopping-lists/{list_id}")
        assert list_resp.status_code == 200
        assert len(list_resp.json()["items"]) == 0

    def test_delete_item_not_found(self, client, test_user):
        create_resp = client.post(
            f"{PREFIX}/shopping-lists/", json={"name": "Delete Not Found"}
        )
        list_id = create_resp.json()["id"]

        response = client.delete(
            f"{PREFIX}/shopping-lists/{list_id}/items/nonexistent-item"
        )
        assert response.status_code == 404
