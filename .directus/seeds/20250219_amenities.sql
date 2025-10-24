INSERT INTO public.amenities (id, tenant_id, name, category, icon)
VALUES
        ('6b5bd9f8-70e9-4e40-8f1f-2f2433a861a1', '00000000-0000-0000-0000-000000000000', 'Piscina', 'Comodidades', 'material-symbols:pool'),
        ('8fbc59c8-9f45-4a91-9cc6-1388983af87e', '00000000-0000-0000-0000-000000000000', 'Gimnasio', 'Comodidades', 'material-symbols:exercise'),
        ('5d6f9493-0c97-4b14-9716-41c9150dff8b', '00000000-0000-0000-0000-000000000000', 'Portería 24/7', 'Servicios', 'material-symbols:shield-lock'),
        ('b4b442ab-3c4e-4c9c-972f-2e532a3aa0d0', '00000000-0000-0000-0000-000000000000', 'Coworking', 'Negocio', 'material-symbols:work-outline');

INSERT INTO public.forms (id, tenant_id, name, schema, target)
VALUES
        (
                'e49c2ab1-3b10-4afc-9d5a-ff62446fdc79',
                '00000000-0000-0000-0000-000000000000',
                'Intake Propietario',
                '[{"name":"full_name","label":"Nombre completo","type":"text","width":"100"},{"name":"email","label":"Correo","type":"email","width":"50"},{"name":"phone","label":"Teléfono","type":"tel","width":"50"},{"name":"property_code","label":"Código de propiedad","type":"text","width":"50"}]',
                'contact'
        )
ON CONFLICT (id) DO NOTHING;
