"""
Serviço para buscar supermercados reais via Overpass API (OpenStreetMap).
Busca, parseia e salva no banco de dados local com cooldown de 7 dias por região.
"""
import logging
import unicodedata
from datetime import datetime, timedelta
from uuid import uuid4
from typing import List, Optional

import httpx
from sqlalchemy.orm import Session

from ..models.supermarket import Supermarket
from ..models.region_fetch_log import RegionFetchLog

logger = logging.getLogger(__name__)

OVERPASS_URL = "https://overpass-api.de/api/interpreter"
COOLDOWN_DAYS = 7
REQUEST_TIMEOUT = 30


def _normalize(text: str) -> str:
    """Remove acentos e converte para lowercase."""
    if not text:
        return ""
    s = unicodedata.normalize("NFD", text.lower().strip())
    return "".join(c for c in s if unicodedata.category(c) != "Mn")


def _region_key_city(city: str) -> str:
    return f"city:{_normalize(city)}"


def _region_key_coords(lat: float, lng: float) -> str:
    return f"coords:{round(lat, 1)}:{round(lng, 1)}"


def _is_on_cooldown(db: Session, region_key: str) -> bool:
    """Verifica se a região já foi buscada nos últimos COOLDOWN_DAYS dias."""
    log = db.query(RegionFetchLog).filter(
        RegionFetchLog.region_key == region_key
    ).first()
    if not log:
        return False
    return (datetime.utcnow() - log.fetched_at) < timedelta(days=COOLDOWN_DAYS)


def _save_fetch_log(db: Session, region_key: str, fetch_type: str, count: int):
    """Salva ou atualiza o log de fetch para a região."""
    log = db.query(RegionFetchLog).filter(
        RegionFetchLog.region_key == region_key
    ).first()
    if log:
        log.results_count = count
        log.fetched_at = datetime.utcnow()
    else:
        log = RegionFetchLog(
            id=str(uuid4()),
            region_key=region_key,
            fetch_type=fetch_type,
            results_count=count,
            fetched_at=datetime.utcnow(),
        )
        db.add(log)
    db.commit()


def build_query_by_city(city: str) -> str:
    """Constrói query Overpass QL para buscar supermercados por cidade."""
    return f"""
[out:json][timeout:{REQUEST_TIMEOUT}];
area["name"="{city}"]["admin_level"~"^(8|6)$"]->.searchArea;
(
  node["shop"="supermarket"](area.searchArea);
  way["shop"="supermarket"](area.searchArea);
  relation["shop"="supermarket"](area.searchArea);
);
out center 200;
"""


def build_query_by_coords(lat: float, lng: float, radius_m: int = 5000) -> str:
    """Constrói query Overpass QL para buscar supermercados por coordenadas."""
    return f"""
[out:json][timeout:{REQUEST_TIMEOUT}];
(
  node["shop"="supermarket"](around:{radius_m},{lat},{lng});
  way["shop"="supermarket"](around:{radius_m},{lat},{lng});
  relation["shop"="supermarket"](around:{radius_m},{lat},{lng});
);
out center 200;
"""


def fetch_from_overpass(query: str) -> List[dict]:
    """Executa query na Overpass API e retorna lista de elements."""
    try:
        with httpx.Client(timeout=REQUEST_TIMEOUT + 5) as client:
            resp = client.post(OVERPASS_URL, data={"data": query})
            resp.raise_for_status()
            data = resp.json()
            return data.get("elements", [])
    except httpx.TimeoutException:
        logger.warning("Overpass API timeout após %ds", REQUEST_TIMEOUT)
        return []
    except httpx.HTTPStatusError as e:
        logger.warning("Overpass API HTTP error: %s", e.response.status_code)
        return []
    except Exception as e:
        logger.warning("Overpass API error: %s", e)
        return []


def parse_osm_element(element: dict, city_hint: str = "") -> Optional[dict]:
    """Converte elemento OSM para dict compatível com o modelo Supermarket."""
    tags = element.get("tags", {})

    # Coordenadas: node tem lat/lon direto, way/relation usa center
    lat = element.get("lat") or (element.get("center", {}).get("lat"))
    lng = element.get("lon") or (element.get("center", {}).get("lon"))

    if lat is None or lng is None:
        return None

    osm_type = element.get("type", "node")
    osm_id = element.get("id", 0)
    place_id = f"osm:{osm_type}:{osm_id}"

    name = tags.get("name") or tags.get("brand") or "Supermercado"

    # Montar endereço
    addr_parts = []
    street = tags.get("addr:street", "")
    number = tags.get("addr:housenumber", "")
    suburb = tags.get("addr:suburb", "")
    if street:
        addr_parts.append(f"{street}, {number}".strip(", ") if number else street)
    if suburb:
        addr_parts.append(suburb)
    address = " - ".join(addr_parts) if addr_parts else None

    city = tags.get("addr:city") or city_hint or ""

    return {
        "place_id": place_id,
        "name": name,
        "address": address,
        "city": city,
        "state": tags.get("addr:state", ""),
        "latitude": float(lat),
        "longitude": float(lng),
        "phone": tags.get("phone"),
        "website": tags.get("website"),
    }


def _upsert_supermarkets(db: Session, parsed: List[dict]) -> int:
    """Insere supermercados novos no banco. Deduplicação por place_id e nome+cidade."""
    inserted = 0
    for data in parsed:
        # 1. Check by place_id
        existing = db.query(Supermarket).filter(
            Supermarket.place_id == data["place_id"]
        ).first()
        if existing:
            continue

        # 2. Check by normalized name + city
        name_norm = _normalize(data["name"])
        city_norm = _normalize(data["city"])
        all_in_city = db.query(Supermarket).filter(
            Supermarket.city.isnot(None)
        ).all()
        duplicate = any(
            _normalize(s.name) == name_norm and _normalize(s.city) == city_norm
            for s in all_in_city
        )
        if duplicate:
            continue

        # 3. Insert
        supermarket = Supermarket(
            id=str(uuid4()),
            place_id=data["place_id"],
            name=data["name"],
            address=data["address"],
            city=data["city"],
            state=data.get("state"),
            latitude=data["latitude"],
            longitude=data["longitude"],
            phone=data.get("phone"),
            website=data.get("website"),
        )
        db.add(supermarket)
        inserted += 1

    if inserted > 0:
        db.commit()
    return inserted


def fetch_and_save_by_city(db: Session, city: str) -> int:
    """
    Busca supermercados pela cidade via Overpass e salva no banco.
    Retorna quantidade de novos supermercados inseridos.
    """
    if not city or not city.strip():
        return 0

    region_key = _region_key_city(city)
    if _is_on_cooldown(db, region_key):
        logger.info("Região '%s' em cooldown, pulando fetch", region_key)
        return 0

    logger.info("Buscando supermercados no Overpass para cidade: %s", city)
    query = build_query_by_city(city.strip())
    elements = fetch_from_overpass(query)

    parsed = []
    for el in elements:
        data = parse_osm_element(el, city_hint=city.strip())
        if data:
            parsed.append(data)

    inserted = _upsert_supermarkets(db, parsed)
    _save_fetch_log(db, region_key, "city", len(parsed))
    logger.info(
        "Overpass cidade '%s': %d elementos, %d parseados, %d inseridos",
        city, len(elements), len(parsed), inserted
    )
    return inserted


def fetch_and_save_by_coords(
    db: Session, lat: float, lng: float,
    radius_m: int = 5000, city_hint: str = ""
) -> int:
    """
    Busca supermercados por coordenadas via Overpass e salva no banco.
    Retorna quantidade de novos supermercados inseridos.
    """
    region_key = _region_key_coords(lat, lng)
    if _is_on_cooldown(db, region_key):
        logger.info("Região '%s' em cooldown, pulando fetch", region_key)
        return 0

    logger.info("Buscando supermercados no Overpass para coords: %s,%s r=%dm", lat, lng, radius_m)
    query = build_query_by_coords(lat, lng, radius_m)
    elements = fetch_from_overpass(query)

    parsed = []
    for el in elements:
        data = parse_osm_element(el, city_hint=city_hint)
        if data:
            parsed.append(data)

    inserted = _upsert_supermarkets(db, parsed)
    _save_fetch_log(db, region_key, "coords", len(parsed))
    logger.info(
        "Overpass coords (%s,%s): %d elementos, %d parseados, %d inseridos",
        lat, lng, len(elements), len(parsed), inserted
    )
    return inserted
