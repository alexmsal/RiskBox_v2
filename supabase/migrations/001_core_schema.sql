-- RiskBox Core Schema
-- Migration 001: Core tables, indexes, RLS policies, triggers

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- TABLES
-- ============================================================

-- Organizations (tenants)
CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    inn VARCHAR(12),
    industry VARCHAR(100),
    size VARCHAR(50),
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- User profiles (extends Supabase auth.users)
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    email VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) NOT NULL DEFAULT 'viewer',
    position VARCHAR(255),
    department VARCHAR(255),
    avatar_url TEXT,
    settings JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Risk categories
CREATE TABLE risk_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    color VARCHAR(7),
    parent_id UUID REFERENCES risk_categories(id),
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- Risks (core entity)
CREATE TABLE risks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    code VARCHAR(50),
    name VARCHAR(500) NOT NULL,
    description TEXT,
    category_id UUID REFERENCES risk_categories(id),
    owner_id UUID REFERENCES user_profiles(id),
    status VARCHAR(50) DEFAULT 'identified',

    -- Inherent risk
    inherent_likelihood INTEGER CHECK (inherent_likelihood BETWEEN 1 AND 5),
    inherent_impact INTEGER CHECK (inherent_impact BETWEEN 1 AND 5),
    inherent_score INTEGER GENERATED ALWAYS AS (inherent_likelihood * inherent_impact) STORED,

    -- Residual risk
    residual_likelihood INTEGER CHECK (residual_likelihood BETWEEN 1 AND 5),
    residual_impact INTEGER CHECK (residual_impact BETWEEN 1 AND 5),
    residual_score INTEGER GENERATED ALWAYS AS (residual_likelihood * residual_impact) STORED,

    risk_appetite VARCHAR(50),
    response_strategy VARCHAR(50),
    identified_date DATE DEFAULT CURRENT_DATE,
    review_date DATE,
    tags TEXT[],
    metadata JSONB DEFAULT '{}',

    created_by UUID REFERENCES user_profiles(id),
    updated_by UUID REFERENCES user_profiles(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- Risk assessments (history)
CREATE TABLE risk_assessments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    risk_id UUID NOT NULL REFERENCES risks(id),
    assessed_by UUID REFERENCES user_profiles(id),
    assessment_date DATE DEFAULT CURRENT_DATE,
    likelihood INTEGER NOT NULL CHECK (likelihood BETWEEN 1 AND 5),
    impact INTEGER NOT NULL CHECK (impact BETWEEN 1 AND 5),
    score INTEGER GENERATED ALWAYS AS (likelihood * impact) STORED,
    rationale TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Controls
CREATE TABLE controls (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    risk_id UUID NOT NULL REFERENCES risks(id),
    name VARCHAR(500) NOT NULL,
    description TEXT,
    type VARCHAR(50),
    status VARCHAR(50) DEFAULT 'planned',
    owner_id UUID REFERENCES user_profiles(id),
    effectiveness VARCHAR(50),
    due_date DATE,
    completed_date DATE,
    created_by UUID REFERENCES user_profiles(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- KRI definitions
CREATE TABLE kri_definitions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    name VARCHAR(500) NOT NULL,
    description TEXT,
    unit VARCHAR(100),
    frequency VARCHAR(50) DEFAULT 'monthly',
    threshold_green DECIMAL,
    threshold_yellow DECIMAL,
    threshold_red DECIMAL,
    direction VARCHAR(10) DEFAULT 'lower',
    risk_id UUID REFERENCES risks(id),
    owner_id UUID REFERENCES user_profiles(id),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- KRI values (time series)
CREATE TABLE kri_values (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    kri_id UUID NOT NULL REFERENCES kri_definitions(id),
    value DECIMAL NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    status VARCHAR(20),
    comment TEXT,
    recorded_by UUID REFERENCES user_profiles(id),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Audit log
CREATE TABLE audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES organizations(id),
    user_id UUID REFERENCES user_profiles(id),
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id UUID,
    changes JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- INDEXES
-- ============================================================

CREATE INDEX idx_risks_tenant ON risks(tenant_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_risks_category ON risks(category_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_risks_owner ON risks(owner_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_risks_status ON risks(tenant_id, status) WHERE deleted_at IS NULL;
CREATE INDEX idx_risk_assessments_risk ON risk_assessments(risk_id);
CREATE INDEX idx_controls_risk ON controls(risk_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_kri_values_kri ON kri_values(kri_id);
CREATE INDEX idx_kri_values_period ON kri_values(kri_id, period_start);
CREATE INDEX idx_audit_log_tenant ON audit_log(tenant_id);
CREATE INDEX idx_audit_log_entity ON audit_log(entity_type, entity_id);
CREATE INDEX idx_user_profiles_tenant ON user_profiles(tenant_id);

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================

ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE risk_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE risks ENABLE ROW LEVEL SECURITY;
ALTER TABLE risk_assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE controls ENABLE ROW LEVEL SECURITY;
ALTER TABLE kri_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE kri_values ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;

-- Helper: get current user's tenant_id
-- (SELECT tenant_id FROM user_profiles WHERE id = auth.uid())

-- Organizations
CREATE POLICY "Users can view their organization"
    ON organizations FOR SELECT
    USING (id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- User Profiles
CREATE POLICY "Users can view profiles in their organization"
    ON user_profiles FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can update own profile"
    ON user_profiles FOR UPDATE
    USING (id = auth.uid());

-- Risk Categories
CREATE POLICY "Users can view risk categories of their organization"
    ON risk_categories FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert risk categories in their organization"
    ON risk_categories FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can update risk categories in their organization"
    ON risk_categories FOR UPDATE
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- Risks
CREATE POLICY "Users can view risks of their organization"
    ON risks FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert risks in their organization"
    ON risks FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can update risks in their organization"
    ON risks FOR UPDATE
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- Risk Assessments
CREATE POLICY "Users can view assessments of their organization"
    ON risk_assessments FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert assessments in their organization"
    ON risk_assessments FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- Controls
CREATE POLICY "Users can view controls of their organization"
    ON controls FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert controls in their organization"
    ON controls FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can update controls in their organization"
    ON controls FOR UPDATE
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- KRI Definitions
CREATE POLICY "Users can view KRI definitions of their organization"
    ON kri_definitions FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert KRI definitions in their organization"
    ON kri_definitions FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can update KRI definitions in their organization"
    ON kri_definitions FOR UPDATE
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- KRI Values
CREATE POLICY "Users can view KRI values of their organization"
    ON kri_values FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Users can insert KRI values in their organization"
    ON kri_values FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- Audit Log
CREATE POLICY "Users can view audit log of their organization"
    ON audit_log FOR SELECT
    USING (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

CREATE POLICY "Service can insert audit log"
    ON audit_log FOR INSERT
    WITH CHECK (tenant_id = (SELECT tenant_id FROM user_profiles WHERE id = auth.uid()));

-- ============================================================
-- TRIGGERS
-- ============================================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at BEFORE UPDATE ON organizations
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER set_updated_at BEFORE UPDATE ON user_profiles
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER set_updated_at BEFORE UPDATE ON risk_categories
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER set_updated_at BEFORE UPDATE ON risks
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER set_updated_at BEFORE UPDATE ON controls
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER set_updated_at BEFORE UPDATE ON kri_definitions
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Auto-generate risk code
CREATE OR REPLACE FUNCTION generate_risk_code()
RETURNS TRIGGER AS $$
DECLARE
    next_num INTEGER;
BEGIN
    IF NEW.code IS NULL THEN
        SELECT COALESCE(MAX(CAST(SUBSTRING(code FROM 3) AS INTEGER)), 0) + 1
        INTO next_num
        FROM risks
        WHERE tenant_id = NEW.tenant_id AND code LIKE 'R-%';
        NEW.code = 'R-' || LPAD(next_num::TEXT, 3, '0');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_risk_code BEFORE INSERT ON risks
FOR EACH ROW EXECUTE FUNCTION generate_risk_code();
