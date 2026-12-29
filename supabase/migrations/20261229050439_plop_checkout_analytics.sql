alter table public.plop_events
  drop constraint plop_events_event_check,
  drop constraint plop_events_details_check,
  add constraint plop_events_event_check check (event in (
    'page_view', 'product_view', 'select_product', 'add_to_cart', 'remove_from_cart',
    'checkout_started', 'order_sent', 'receipt_uploaded', 'whatsapp_click',
    'instagram_click', 'email_click', 'ver_producto', 'agregar_seleccion', 'elegir_fecha',
    'enviar_solicitud', 'clic_whatsapp', 'seguimiento_pedido', 'subir_comprobante',
    'personalization_started', 'validation_error', 'submit_attempt', 'submit_error',
    'selection_started', 'selection_whatsapp', 'checkout_issue'
  )),
  add constraint plop_events_details_check check (
    jsonb_typeof(details) = 'object'
    and (details - array['field', 'type', 'reason', 'utmContent']) = '{}'::jsonb
    and (not (details ? 'field') or details->>'field' in (
      'name', 'phone', 'email', 'locality', 'date', 'consent', 'names',
      'career', 'colors', 'phrase', 'choice'
    ))
    and (not (details ? 'type') or details->>'type' in ('required', 'format', 'technical'))
    and (not (details ? 'reason') or details->>'reason' in (
      'date_too_soon', 'date_closed', 'capacity_full', 'calendar_unavailable',
      'network', 'server', 'rejected', 'duplicate', 'price_changed'
    ))
    and (not (details ? 'utmContent') or (
      jsonb_typeof(details->'utmContent') = 'string'
      and details->>'utmContent' ~ '^[A-Za-z0-9_.-]{1,80}$'
      and details->>'utmContent' !~ '[0-9]{9}'
    ))
  );
