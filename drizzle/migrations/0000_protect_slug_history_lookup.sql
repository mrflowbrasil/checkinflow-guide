DROP POLICY IF EXISTS "Public reads slug history" ON public.property_slug_history;
DROP POLICY IF EXISTS "slug history readable by everyone" ON public.tenant_slug_history;

REVOKE SELECT ON public.property_slug_history FROM anon, authenticated;
REVOKE SELECT ON public.tenant_slug_history FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.resolve_property_slug(_slug text)
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT h.property_id
  FROM public.property_slug_history AS h
  JOIN public.properties AS p ON p.id = h.property_id
  WHERE h.slug = _slug
    AND length(_slug) BETWEEN 1 AND 150
    AND p.status = 'active'
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.resolve_tenant_slug(_slug text)
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT h.tenant_id
  FROM public.tenant_slug_history AS h
  JOIN public.tenants AS t ON t.id = h.tenant_id
  WHERE h.slug = _slug
    AND length(_slug) BETWEEN 1 AND 150
    AND t.is_active = true
  LIMIT 1;
$$;

REVOKE ALL ON FUNCTION public.resolve_property_slug(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.resolve_tenant_slug(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.resolve_property_slug(text) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.resolve_tenant_slug(text) TO anon, authenticated, service_role;

COMMENT ON FUNCTION public.resolve_property_slug(text) IS 'Resolve uma slug histórica exata para um imóvel ativo sem expor o histórico completo.';
COMMENT ON FUNCTION public.resolve_tenant_slug(text) IS 'Resolve uma slug histórica exata para um workspace ativo sem expor o histórico completo.';