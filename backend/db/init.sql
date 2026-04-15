-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

-- ============================================
-- TABLE 1: Roads Network
-- Stores every road segment in the city
-- ============================================
CREATE TABLE IF NOT EXISTS roads (
    id              SERIAL PRIMARY KEY,
    road_name       VARCHAR(255) NOT NULL,
    ward            VARCHAR(100),                    -- Mumbai ward (A, B, C... T)
    road_type       VARCHAR(50),                     -- arterial, collector, local
    geometry        GEOMETRY(LINESTRING, 4326),      -- GPS line of the road
    length_meters   FLOAT,
    health_score    FLOAT DEFAULT 100.0,             -- 0 (destroyed) to 100 (perfect)
    last_repaired   DATE,
    created_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- TABLE 2: Damage Reports (Ground Eye)
-- Every pothole/crack detected by YOLOv8
-- ============================================
CREATE TABLE IF NOT EXISTS damage_reports (
    id              SERIAL PRIMARY KEY,
    road_id         INTEGER REFERENCES roads(id),
    damage_type     VARCHAR(50) NOT NULL,            -- pothole, longitudinal_crack,
                                                     -- transverse_crack, alligator_crack
    severity        VARCHAR(20) NOT NULL,            -- low, medium, high, critical
    confidence      FLOAT,                           -- YOLOv8 confidence score (0-1)
    location        GEOMETRY(POINT, 4326),           -- exact GPS coordinates
    image_url       TEXT,                            -- path to uploaded image
    reported_by     VARCHAR(100),                    -- citizen / dashcam / authority
    status          VARCHAR(30) DEFAULT 'pending',   -- pending, scheduled, repaired
    traffic_score   INTEGER DEFAULT 0,               -- 0-10, how busy this road is
    priority_score  FLOAT,                           -- severity × traffic (computed)
    created_at      TIMESTAMP DEFAULT NOW(),
    resolved_at     TIMESTAMP
);

-- ============================================
-- TABLE 3: Satellite Tiles (Sky Eye)
-- Monthly snapshots for albedo tracking
-- ============================================
CREATE TABLE IF NOT EXISTS satellite_tiles (
    id              SERIAL PRIMARY KEY,
    road_id         INTEGER REFERENCES roads(id),
    captured_at     DATE NOT NULL,
    tile_url        TEXT,
    albedo_score    FLOAT,                           -- 0=jet black, 1=bright grey
    texture_score   FLOAT,                           -- surface roughness index
    predicted_rul   INTEGER,                         -- Remaining Useful Life (days)
    flag            VARCHAR(30) DEFAULT 'healthy',   -- healthy, watch, pre-failure
    geometry        GEOMETRY(POLYGON, 4326),         -- bounding box of the tile
    created_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- TABLE 4: Construction Audit Log
-- Satellite-verified vs contractor invoices
-- ============================================
CREATE TABLE IF NOT EXISTS construction_audits (
    id                  SERIAL PRIMARY KEY,
    contractor_name     VARCHAR(255),
    invoice_number      VARCHAR(100),
    claimed_length_m    FLOAT,                       -- what contractor billed for
    verified_length_m   FLOAT,                       -- what satellite actually shows
    discrepancy_m       FLOAT,                       -- difference (fraud detection)
    audit_status        VARCHAR(30) DEFAULT 'pending', -- pending, verified, flagged
    geometry            GEOMETRY(LINESTRING, 4326),  -- satellite-detected road line
    audited_at          TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- TABLE 5: Ambulance Routes
-- ACO-generated safe paths
-- ============================================
CREATE TABLE IF NOT EXISTS ambulance_routes (
    id              SERIAL PRIMARY KEY,
    origin          GEOMETRY(POINT, 4326),
    destination     GEOMETRY(POINT, 4326),
    route_geometry  GEOMETRY(LINESTRING, 4326),      -- the actual path
    distance_m      FLOAT,
    est_time_sec    INTEGER,
    damage_score    FLOAT,                           -- total roughness on this path
    algorithm       VARCHAR(50) DEFAULT 'ACO',
    created_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- INDEXES for fast geospatial queries
-- ============================================
CREATE INDEX idx_roads_geometry
    ON roads USING GIST(geometry);

CREATE INDEX idx_damage_location
    ON damage_reports USING GIST(location);

CREATE INDEX idx_satellite_geometry
    ON satellite_tiles USING GIST(geometry);

CREATE INDEX idx_damage_status
    ON damage_reports(status);

CREATE INDEX idx_damage_priority
    ON damage_reports(priority_score DESC);