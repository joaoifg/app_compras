"""
Mapeamento estático de cidades adjacentes por região metropolitana.
Permite expandir buscas para incluir cidades vizinhas.
"""

ADJACENT_CITIES: dict[str, list[str]] = {
    # Entorno de Brasília / DF
    "Brasília": ["Cidade Ocidental", "Valparaíso de Goiás", "Novo Gama", "Águas Lindas de Goiás", "Luziânia", "Planaltina", "Formosa", "Santo Antônio do Descoberto", "Ceilândia", "Taguatinga"],
    "Cidade Ocidental": ["Brasília", "Valparaíso de Goiás", "Novo Gama", "Luziânia"],
    "Valparaíso de Goiás": ["Brasília", "Cidade Ocidental", "Novo Gama", "Luziânia"],
    "Novo Gama": ["Brasília", "Cidade Ocidental", "Valparaíso de Goiás", "Luziânia", "Santa Maria"],
    "Luziânia": ["Brasília", "Cidade Ocidental", "Valparaíso de Goiás", "Novo Gama"],
    "Águas Lindas de Goiás": ["Brasília", "Santo Antônio do Descoberto", "Ceilândia"],
    "Planaltina": ["Brasília", "Formosa"],
    "Formosa": ["Brasília", "Planaltina"],
    "Santo Antônio do Descoberto": ["Brasília", "Águas Lindas de Goiás"],
    # Grande São Paulo
    "São Paulo": ["Guarulhos", "Osasco", "São Bernardo do Campo", "Santo André", "Diadema", "Mauá", "Carapicuíba", "Barueri", "Taboão da Serra", "Cotia", "Itaquaquecetuba", "Mogi das Cruzes", "Suzano", "Embu das Artes", "São Caetano do Sul"],
    "Guarulhos": ["São Paulo", "Itaquaquecetuba", "Mogi das Cruzes"],
    "Osasco": ["São Paulo", "Barueri", "Carapicuíba"],
    "São Bernardo do Campo": ["São Paulo", "Santo André", "Diadema", "Mauá", "São Caetano do Sul"],
    "Santo André": ["São Paulo", "São Bernardo do Campo", "Mauá", "Diadema", "São Caetano do Sul"],
    # Grande Rio
    "Rio de Janeiro": ["Niterói", "São Gonçalo", "Duque de Caxias", "Nova Iguaçu", "São João de Meriti", "Belford Roxo"],
    "Niterói": ["Rio de Janeiro", "São Gonçalo"],
    "Duque de Caxias": ["Rio de Janeiro", "Nova Iguaçu", "São João de Meriti", "Belford Roxo"],
    # Grande BH
    "Belo Horizonte": ["Contagem", "Betim", "Ribeirão das Neves", "Santa Luzia", "Ibirité", "Sabará"],
    "Contagem": ["Belo Horizonte", "Betim"],
    # Grande Curitiba
    "Curitiba": ["São José dos Pinhais", "Colombo", "Araucária", "Pinhais", "Campo Largo"],
    # Grande Goiânia
    "Goiânia": ["Aparecida de Goiânia", "Trindade", "Senador Canedo", "Goianira"],
    "Aparecida de Goiânia": ["Goiânia", "Senador Canedo"],
    # Grande Porto Alegre
    "Porto Alegre": ["Canoas", "Gravataí", "Viamão", "Novo Hamburgo", "São Leopoldo", "Cachoeirinha", "Alvorada"],
    "Canoas": ["Porto Alegre", "Cachoeirinha", "Nova Santa Rita"],
    # Grande Recife
    "Recife": ["Olinda", "Jaboatão dos Guararapes", "Paulista", "Camaragibe"],
    "Olinda": ["Recife", "Paulista"],
    # Grande Salvador
    "Salvador": ["Lauro de Freitas", "Camaçari", "Simões Filho"],
    # Baixada Santista
    "Santos": ["São Vicente", "Guarujá", "Praia Grande", "Cubatão"],
    # Grande Campinas
    "Campinas": ["Hortolândia", "Sumaré", "Indaiatuba", "Valinhos", "Paulínia"],
}


def get_cities_with_adjacent(city: str) -> list[str]:
    """Retorna a cidade + todas as adjacentes mapeadas."""
    cities = [city]
    adjacent = ADJACENT_CITIES.get(city, [])
    cities.extend(adjacent)
    return cities
