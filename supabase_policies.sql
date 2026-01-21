-- ============================================================
-- POLÍTICAS DE ROW LEVEL SECURITY (RLS) PARA DESARROLLO
-- ============================================================
-- IMPORTANTE: Estas políticas permiten acceso público a todas las tablas
-- Solo para desarrollo. En producción, debes restringir el acceso.
-- ============================================================

-- 1. TABLA: tcompany
ALTER TABLE tcompany ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tcompany 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tcompany 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tcompany 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tcompany 
    FOR DELETE USING (true);

-- 2. TABLA: tbranch
ALTER TABLE tbranch ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tbranch 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tbranch 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tbranch 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tbranch 
    FOR DELETE USING (true);

-- 3. TABLA: tproduct
ALTER TABLE tproduct ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tproduct 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tproduct 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tproduct 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tproduct 
    FOR DELETE USING (true);

-- 4. TABLA: tinventory
ALTER TABLE tinventory ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tinventory 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tinventory 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tinventory 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tinventory 
    FOR DELETE USING (true);

-- 5. TABLA: tsale
ALTER TABLE tsale ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tsale 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tsale 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tsale 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tsale 
    FOR DELETE USING (true);

-- 6. TABLA: tsale_item
ALTER TABLE tsale_item ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tsale_item 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tsale_item 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tsale_item 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tsale_item 
    FOR DELETE USING (true);

-- 7. TABLA: tprofile
ALTER TABLE tprofile ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Enable read access for all users" ON tprofile 
    FOR SELECT USING (true);

CREATE POLICY "Enable insert access for all users" ON tprofile 
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable update access for all users" ON tprofile 
    FOR UPDATE USING (true);

CREATE POLICY "Enable delete access for all users" ON tprofile 
    FOR DELETE USING (true);

-- ============================================================
-- VERIFICAR QUE LAS POLÍTICAS ESTÉN ACTIVAS
-- ============================================================
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE schemaname = 'public';
