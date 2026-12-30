-- 000112 를 되돌린다 — Argo CD 차트 7.7.23 → 7.7.16, 앱 v2.13.4 → v2.13.3.
UPDATE stack_helm_step_configs
   SET version    = '7.7.16',
       updated_at = NOW()
 WHERE step_name  = 'installing_argocd'
   AND version    = '7.7.23';

UPDATE golden_path_templates t
   SET tools = (
           SELECT jsonb_agg(
                      CASE
                          WHEN elem.value->>'name' = 'Argo CD'
                               AND elem.value->>'helm_version' = '7.7.23'
                               AND elem.value->>'app_version' = 'v2.13.4'
                              THEN elem.value || jsonb_build_object('helm_version', '7.7.16', 'app_version', 'v2.13.3')
                          ELSE elem.value
                      END
                      ORDER BY elem.ordinality)
             FROM jsonb_array_elements(t.tools) WITH ORDINALITY AS elem(value, ordinality)
       ),
       updated_at = NOW()
 WHERE jsonb_typeof(t.tools) = 'array'
   AND EXISTS (
           SELECT 1
             FROM jsonb_array_elements(t.tools) AS elem
            WHERE elem->>'name' = 'Argo CD'
              AND elem->>'helm_version' = '7.7.23'
              AND elem->>'app_version' = 'v2.13.4'
       );
