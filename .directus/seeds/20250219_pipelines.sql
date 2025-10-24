-- Seed Raíces specific pipelines and stages
-- Uses fixed UUIDs so that follow-up scripts can reliably reference stage IDs.

WITH upsert_pipeline AS (
        INSERT INTO public.pipelines (id, name, color, icon, status)
        VALUES
                ('2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Captación', '#2563eb', 'material-symbols:maps-home-work', 'published'),
                ('c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Colocación - Renta', '#f97316', 'material-symbols:key-outline', 'published'),
                ('95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Colocación - Venta', '#22c55e', 'material-symbols:shopping-bag-outline', 'published'),
                ('4c63b520-a538-4f23-8b38-daf2dd9228b7', 'Servicios', '#a855f7', 'material-symbols:handyman-outline-rounded', 'published')
        ON CONFLICT (id) DO UPDATE SET
                name = EXCLUDED.name,
                color = EXCLUDED.color,
                icon = EXCLUDED.icon,
                status = EXCLUDED.status
        RETURNING id
)
SELECT 1;

-- Helper function to upsert stages
CREATE OR REPLACE FUNCTION public._raices_upsert_stage(stage_id uuid, pipeline uuid, label text, sort_order int, color text)
RETURNS void AS $$
BEGIN
        INSERT INTO public.pipeline_stages (id, pipeline, name, color, sort, status)
        VALUES (stage_id, pipeline, label, color, sort_order, 'published')
        ON CONFLICT (id) DO UPDATE SET
                pipeline = EXCLUDED.pipeline,
                name = EXCLUDED.name,
                color = EXCLUDED.color,
                sort = EXCLUDED.sort,
                status = EXCLUDED.status;
END;
$$ LANGUAGE plpgsql;

-- Captación stages
SELECT public._raices_upsert_stage('60e85217-6f1d-4e67-9aa1-2888c2485bd1', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Interés', 100, '#0ea5e9');
SELECT public._raices_upsert_stage('5b27b38c-8526-4764-b60d-b95f2f0fc1da', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Reunión', 200, '#38bdf8');
SELECT public._raices_upsert_stage('a777b77c-8ae6-4aa4-9fa2-63f6ae0cb68b', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Propuesta', 300, '#22d3ee');
SELECT public._raices_upsert_stage('1db5f0ac-1641-4f1f-8b81-a2bf8b98a2cb', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Mandato', 400, '#06b6d4');
SELECT public._raices_upsert_stage('c23af74b-7bfe-48af-bba0-005a10542362', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Recolección Docs', 500, '#0891b2');
SELECT public._raices_upsert_stage('f1d1c08d-7d06-45d5-b38a-9c1f59950cf1', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Análisis', 600, '#0f766e');
SELECT public._raices_upsert_stage('4f6df6fc-1025-4b24-bba8-0d837df5ff1e', '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f', 'Listo para Comercializar', 700, '#0d9488');

-- Colocación Renta stages
SELECT public._raices_upsert_stage('8f315f88-0436-46c2-9d79-7f5fd1fa1e49', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Lead Nuevo', 100, '#fde68a');
SELECT public._raices_upsert_stage('6c3f1033-5dd8-49e6-9cec-b0e9662664cf', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Calificación IA', 200, '#fcd34d');
SELECT public._raices_upsert_stage('b6738622-bd08-4f95-bf5b-02c11a6bda3a', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Pre-validado Ingresos', 300, '#fbbf24');
SELECT public._raices_upsert_stage('03e9502f-742d-4838-a5fd-159a1d6050c3', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Tour Virtual', 400, '#f59e0b');
SELECT public._raices_upsert_stage('d9b7840c-2059-48f4-b2ca-61fe986b4b45', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Visita Presencial', 500, '#d97706');
SELECT public._raices_upsert_stage('5d264d6b-304d-4e6c-97e2-52bde995702d', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'KYC / Docs', 600, '#b45309');
SELECT public._raices_upsert_stage('db5e69d8-15b8-4922-b6f7-c5c25f5cd1df', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Negociación', 700, '#92400e');
SELECT public._raices_upsert_stage('c29d6328-f214-41c1-80db-749d70e887a9', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Contrato', 800, '#78350f');
SELECT public._raices_upsert_stage('f4f64211-0a70-4a2f-bb6e-64b25416d0c3', 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737', 'Entregado', 900, '#451a03');

-- Colocación Venta stages
SELECT public._raices_upsert_stage('e5bd49fa-84e4-4b81-8fd7-624e8bd85f2d', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Lead Nuevo', 100, '#bbf7d0');
SELECT public._raices_upsert_stage('8734eb2f-05a1-41cc-84aa-8ae6ece66d9f', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Calificación IA', 200, '#86efac');
SELECT public._raices_upsert_stage('c6b8cf63-6a5f-4f47-af88-a5f8651b06e2', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Capacidad de Compra', 300, '#4ade80');
SELECT public._raices_upsert_stage('c27b1b50-39eb-4e95-a325-8b793f0c1d55', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Tour Virtual', 400, '#22c55e');
SELECT public._raices_upsert_stage('8d1d400c-15f9-417b-8d21-4c5d4e4ee3cf', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Visita Presencial', 500, '#16a34a');
SELECT public._raices_upsert_stage('b25146b6-2d3e-4c34-88fe-8d3794476cfc', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Negociación', 600, '#15803d');
SELECT public._raices_upsert_stage('6297a2f2-4d22-43f6-9d07-6fa2c4aea40f', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Contrato', 700, '#166534');
SELECT public._raices_upsert_stage('d92dd8b4-d4d1-41a8-8e7d-c3faed7dedcc', '95fa6fa2-b65f-4f10-a198-b55a158efb36', 'Entregado', 800, '#14532d');

-- Servicios stages
SELECT public._raices_upsert_stage('3a7b62f2-04bc-45b2-9e1c-7411c4f58344', '4c63b520-a538-4f23-8b38-daf2dd9228b7', 'Nuevo', 100, '#f5d0fe');
SELECT public._raices_upsert_stage('8fa15ce9-41f6-41a1-92f4-0ef187d0c7f9', '4c63b520-a538-4f23-8b38-daf2dd9228b7', 'En Ejecución', 200, '#e879f9');
SELECT public._raices_upsert_stage('c2d5d1a2-55a9-4acb-81e4-d09fb6f6e8ab', '4c63b520-a538-4f23-8b38-daf2dd9228b7', 'Cierre', 300, '#c026d3');

-- Clean up helper
DROP FUNCTION IF EXISTS public._raices_upsert_stage(uuid, uuid, text, int, text);
