-- Argo CD 를 차트 7.7.16 → 7.7.23, 앱 v2.13.3 → v2.13.4 로 올린다.
--
-- 설치는 stack_helm_step_configs 의 버전을 코드 기본값(internal/stack/domain/connection.go 의
-- ArgoCDChartVersion)보다 먼저 본다. 이 행을 두면 상수를 올려도 DB 가 있는 설치본은 계속
-- 7.7.16 을 깐다. 템플릿의 버전은 화면과 설치 계획이 보여 주는 값이라 함께 옮긴다. 과거 시드
-- 마이그레이션(000056 · 000062 등)은 이미 적용된 이력이라 고치지 않는다.
--
-- 호환성 매트릭스는 여기서 쓰지 않는다 — 원본이 catalog/compatibility/*.yaml 이고 API 가 기동할
-- 때 맞춘다(000110).
--
-- 7.7.16 / v2.13.3 인 항목만 바꾼다. 운영자가 다른 버전으로 고친 행은 그대로다(idempotent).
-- 이미 설치된 스택의 Argo CD 는 이 마이그레이션으로 바뀌지 않는다.
UPDATE stack_helm_step_configs
   SET version    = '7.7.23',
       updated_at = NOW()
 WHERE step_name  = 'installing_argocd'
   AND version    = '7.7.16';

-- 배열은 순서를 지켜야 화면의 도구 나열 순서가 바뀌지 않는다.
UPDATE golden_path_templates t
   SET tools = (
           SELECT jsonb_agg(
                      CASE
                          WHEN elem.value->>'name' = 'Argo CD'
                               AND elem.value->>'helm_version' = '7.7.16'
                               AND elem.value->>'app_version' = 'v2.13.3'
                              THEN elem.value || jsonb_build_object('helm_version', '7.7.23', 'app_version', 'v2.13.4')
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
              AND elem->>'helm_version' = '7.7.16'
              AND elem->>'app_version' = 'v2.13.3'
       );
