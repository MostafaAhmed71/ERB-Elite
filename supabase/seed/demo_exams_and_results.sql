-- =============================================================
-- بذر تجريبي: 5 اختبارات × 9 مواد × 3 صفوف + نتائج متنوعة
-- الوسم: seed:demo-exams-v1
-- نفّذ في محرر SQL لـ Supabase (كمسؤول)
-- =============================================================
BEGIN;

-- حذف بذرة سابقة
DELETE FROM public.exam_results
WHERE exam_id IN (SELECT id FROM public.exams WHERE description = 'seed:demo-exams-v1');
DELETE FROM public.exam_questions
WHERE exam_id IN (SELECT id FROM public.exams WHERE description = 'seed:demo-exams-v1');
DELETE FROM public.exams WHERE description = 'seed:demo-exams-v1';

DO $seed$
DECLARE
  v_creator UUID;
  v_grade TEXT;
  v_subject TEXT;
  v_exam RECORD;
  v_exam_id UUID;
  v_exam_idx INT;
  v_kind RECORD;
  v_skill RECORD;
  v_q RECORD;
  v_student RECORD;
  v_qids UUID[];
  v_qcount INT;
  v_target_pct NUMERIC;
  v_correct INT;
  v_score NUMERIC;
  v_details JSONB;
  v_item JSONB;
  v_answer TEXT;
  v_is_correct BOOLEAN;
  v_tier INT;
  v_class_bonus NUMERIC;
  v_participate BOOLEAN;
  v_pattern INT;
  v_i INT;
  v_submitted TIMESTAMPTZ;
  v_strategy INT;
BEGIN
  SELECT id INTO v_creator FROM public.users
  WHERE role IN ('supervisor', 'principal', 'admin')
  ORDER BY CASE role WHEN 'supervisor' THEN 0 WHEN 'principal' THEN 1 ELSE 2 END
  LIMIT 1;
  IF v_creator IS NULL THEN
    RAISE EXCEPTION 'لا يوجد مشرف/مدير لإنشاء الاختبارات — أنشئ حساب مشرف أولاً';
  END IF;

  -- ── الأول المتوسط / الرياضيات ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'الأعداد والعمليات الحسابية', 'الجمع والطرح والضرب والقسمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'الكسور والأعداد العشرية', 'فهم وتحويل وعمليات على الكسور', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'النسب والتناسب', 'حل مسائل النسبة والتناسب', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'الهندسة والقياس', 'المحيط والمساحة والحجم والزوايا', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'الإحصاء والاحتمالات', 'قراءة الجداول والرسوم البيانية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'الأعداد الطبيعية', 'قراءة وكتابة الأعداد ومقارنتها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الرياضيات', 'جداول الضرب والقسمة', 'حفظ واستخدام جداول الضرب', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الرياضيات — النسب والتناسب',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الرياضيات — الأعداد الطبيعية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد الطبيعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الرياضيات — الأعداد الطبيعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الرياضيات — جداول الضرب والقسمة',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'جداول الضرب والقسمة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الرياضيات — جداول الضرب والقسمة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الرياضيات — النسب والتناسب',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات');

  -- اختبار 1/5: اختبار تشخيصي — الرياضيات
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الرياضيات
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الرياضيات
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الرياضيات
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الرياضيات
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / العلوم ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'العلوم', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'العلوم', 'الخلايا والكائنات الحية', 'بناء الكائنات الحية ووظائفها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'العلوم', 'الطاقة والتحولات', 'أشكال الطاقة وتحولاتها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'العلوم', 'المواد وخصائصها', 'حالات المادة وخصائصها الفيزيائية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'العلوم', 'القوى والحركة', 'قوانين الحركة والقوى المؤثرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'العلوم', 'البيئة والتوازن', 'النظم البيئية والتوازن البيئي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — العلوم — الطاقة والتحولات',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — العلوم — المواد وخصائصها',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — العلوم — القوى والحركة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — العلوم — البيئة والتوازن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — العلوم — الطاقة والتحولات',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — العلوم — المواد وخصائصها',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — العلوم — القوى والحركة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — العلوم — البيئة والتوازن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — العلوم — الطاقة والتحولات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — العلوم — الطاقة والتحولات');

  -- اختبار 1/5: اختبار تشخيصي — العلوم
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — العلوم
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — العلوم
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — العلوم
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — العلوم
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / لغتي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'لغتي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'لغتي', 'القراءة والفهم', 'فهم النصوص واستخراج الأفكار', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'لغتي', 'النحو والإعراب', 'قواعد اللغة والجملة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'لغتي', 'الإملاء والكتابة', 'كتابة فقرات ونصوص صحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'لغتي', 'البلاغة والتعبير', 'التشبيه والاستعارة والتعبير الأدبي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'لغتي', 'المفردات والمعاني', 'توسيع الحصيلة اللغوية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — لغتي — القراءة والفهم',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — لغتي — النحو والإعراب',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — لغتي — الإملاء والكتابة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — لغتي — البلاغة والتعبير',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — لغتي — المفردات والمعاني',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — لغتي — القراءة والفهم',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — لغتي — النحو والإعراب',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — لغتي — الإملاء والكتابة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — لغتي — البلاغة والتعبير',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — لغتي — المفردات والمعاني',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — لغتي — القراءة والفهم',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — لغتي — النحو والإعراب',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — لغتي — النحو والإعراب');

  -- اختبار 1/5: اختبار تشخيصي — لغتي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — لغتي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — لغتي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — لغتي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — لغتي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / اللغة الإنجليزية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', 'Reading Comprehension', 'فهم النصوص الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', 'Vocabulary', 'المفردات والعبارات الشائعة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', 'Grammar', 'الأزمنة والجمل البسيطة والمركبة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', 'Writing', 'كتابة جمل وفقرات قصيرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'اللغة الإنجليزية', 'Listening & Speaking', 'الاستماع والمحادثة الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — اللغة الإنجليزية — Writing',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — اللغة الإنجليزية — Writing',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary');

  -- اختبار 1/5: اختبار تشخيصي — اللغة الإنجليزية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — اللغة الإنجليزية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — اللغة الإنجليزية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — اللغة الإنجليزية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — اللغة الإنجليزية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / الدراسات الإسلامية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', 'العقيدة', 'أركان الإيمان والتوحيد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', 'الفقه', 'الطهارة والصلاة والأحكام الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', 'الحديث', 'فهم الأحاديث النبوية وأحكامها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', 'السيرة النبوية', 'أحداث من حياة النبي ﷺ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الإسلامية', 'التجويد', 'أحكام التلاوة الصحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الإسلامية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الإسلامية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الإسلامية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الإسلامية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الإسلامية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / الدراسات الاجتماعية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', 'الجغرافيا', 'الخريطة والتضاريس والمناخ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', 'التاريخ', 'الأحداث التاريخية وتحليلها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', 'المواطنة', 'الحقوق والواجبات والمشاركة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', 'الاقتصاد', 'مفاهيم الاحتياج والموارد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الدراسات الاجتماعية', 'الثقافة الوطنية', 'الهوية والانتماء', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الاجتماعية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الاجتماعية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الاجتماعية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الاجتماعية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / الحاسب الآلي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', 'أساسيات الحاسب', 'مكونات الجهاز والأنظمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', 'معالجة النصوص', 'إنشاء وتنسيق المستندات', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', 'جداول البيانات', 'إدخال البيانات والعمليات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', 'البرمجة الأساسية', 'التفكير المنطقي والخوارزميات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'الحاسب الآلي', 'الأمن الرقمي', 'سلامة الاستخدام والخصوصية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص');

  -- اختبار 1/5: اختبار تشخيصي — الحاسب الآلي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الحاسب الآلي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الحاسب الآلي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الحاسب الآلي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الحاسب الآلي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / التربية الفنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', 'الرسم والتلوين', 'تقنيات الرسم والألوان', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', 'التشكيل اليدوي', 'أعمال يدوية وإبداعية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', 'التصميم', 'مبادئ التصميم والتكوين', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', 'الفنون التطبيقية', 'تطبيقات فنية عملية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية الفنية', 'تاريخ الفن', 'مدارس فنية وتحليل أعمال', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية الفنية — التصميم',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية الفنية — التصميم',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي');

  -- اختبار 1/5: اختبار تشخيصي — التربية الفنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية الفنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية الفنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية الفنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية الفنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الأول المتوسط / التربية البدنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', 'اللياقة البدنية', 'تمارين القوة والمرونة والتحمل', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', 'المهارات الحركية', 'الجري والقفز والتنسيق', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', 'الألعاب الجماعية', 'قواعد اللعب والتعاون', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', 'الصحة والسلامة', 'الإحماء والتغذية السليمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الأول المتوسط', 'التربية البدنية', 'الرياضات الفردية', 'مهارات رياضية فردية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية');

  -- اختبار 1/5: اختبار تشخيصي — التربية البدنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الأول المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية البدنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الأول المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية البدنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الأول المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية البدنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الأول المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية البدنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الأول المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الأول المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الأول المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / الرياضيات ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'الأعداد والعمليات الحسابية', 'الجمع والطرح والضرب والقسمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'الكسور والأعداد العشرية', 'فهم وتحويل وعمليات على الكسور', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'النسب والتناسب', 'حل مسائل النسبة والتناسب', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'الهندسة والقياس', 'المحيط والمساحة والحجم والزوايا', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'الإحصاء والاحتمالات', 'قراءة الجداول والرسوم البيانية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'المعادلات البسيطة', 'حل معادلات من الدرجة الأولى', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الرياضيات', 'الأشكال الهندسية', 'محيط ومساحة الأشكال المستوية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الرياضيات — النسب والتناسب',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الرياضيات — المعادلات البسيطة',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'المعادلات البسيطة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الرياضيات — المعادلات البسيطة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الرياضيات — الأشكال الهندسية',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأشكال الهندسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الرياضيات — الأشكال الهندسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الرياضيات — النسب والتناسب',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات');

  -- اختبار 1/5: اختبار تشخيصي — الرياضيات
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الرياضيات
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الرياضيات
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الرياضيات
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الرياضيات
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / العلوم ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', 'الخلايا والكائنات الحية', 'بناء الكائنات الحية ووظائفها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', 'الطاقة والتحولات', 'أشكال الطاقة وتحولاتها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', 'المواد وخصائصها', 'حالات المادة وخصائصها الفيزيائية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', 'القوى والحركة', 'قوانين الحركة والقوى المؤثرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'العلوم', 'البيئة والتوازن', 'النظم البيئية والتوازن البيئي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — العلوم — الطاقة والتحولات',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — العلوم — المواد وخصائصها',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — العلوم — القوى والحركة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — العلوم — البيئة والتوازن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — العلوم — الطاقة والتحولات',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — العلوم — المواد وخصائصها',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — العلوم — القوى والحركة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — العلوم — البيئة والتوازن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — العلوم — الطاقة والتحولات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — العلوم — الطاقة والتحولات');

  -- اختبار 1/5: اختبار تشخيصي — العلوم
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — العلوم
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — العلوم
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — العلوم
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — العلوم
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / لغتي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', 'القراءة والفهم', 'فهم النصوص واستخراج الأفكار', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', 'النحو والإعراب', 'قواعد اللغة والجملة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', 'الإملاء والكتابة', 'كتابة فقرات ونصوص صحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', 'البلاغة والتعبير', 'التشبيه والاستعارة والتعبير الأدبي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'لغتي', 'المفردات والمعاني', 'توسيع الحصيلة اللغوية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — لغتي — القراءة والفهم',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — لغتي — النحو والإعراب',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — لغتي — الإملاء والكتابة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — لغتي — البلاغة والتعبير',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — لغتي — المفردات والمعاني',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — لغتي — القراءة والفهم',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — لغتي — النحو والإعراب',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — لغتي — الإملاء والكتابة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — لغتي — البلاغة والتعبير',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — لغتي — المفردات والمعاني',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — لغتي — القراءة والفهم',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — لغتي — النحو والإعراب',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — لغتي — النحو والإعراب');

  -- اختبار 1/5: اختبار تشخيصي — لغتي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — لغتي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — لغتي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — لغتي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — لغتي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / اللغة الإنجليزية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', 'Reading Comprehension', 'فهم النصوص الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', 'Vocabulary', 'المفردات والعبارات الشائعة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', 'Grammar', 'الأزمنة والجمل البسيطة والمركبة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', 'Writing', 'كتابة جمل وفقرات قصيرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'اللغة الإنجليزية', 'Listening & Speaking', 'الاستماع والمحادثة الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — اللغة الإنجليزية — Writing',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — اللغة الإنجليزية — Writing',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary');

  -- اختبار 1/5: اختبار تشخيصي — اللغة الإنجليزية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — اللغة الإنجليزية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — اللغة الإنجليزية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — اللغة الإنجليزية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — اللغة الإنجليزية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / الدراسات الإسلامية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', 'العقيدة', 'أركان الإيمان والتوحيد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', 'الفقه', 'الطهارة والصلاة والأحكام الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', 'الحديث', 'فهم الأحاديث النبوية وأحكامها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', 'السيرة النبوية', 'أحداث من حياة النبي ﷺ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الإسلامية', 'التجويد', 'أحكام التلاوة الصحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الإسلامية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الإسلامية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الإسلامية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الإسلامية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الإسلامية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / الدراسات الاجتماعية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', 'الجغرافيا', 'الخريطة والتضاريس والمناخ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', 'التاريخ', 'الأحداث التاريخية وتحليلها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', 'المواطنة', 'الحقوق والواجبات والمشاركة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', 'الاقتصاد', 'مفاهيم الاحتياج والموارد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الدراسات الاجتماعية', 'الثقافة الوطنية', 'الهوية والانتماء', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الاجتماعية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الاجتماعية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الاجتماعية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الاجتماعية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / الحاسب الآلي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', 'أساسيات الحاسب', 'مكونات الجهاز والأنظمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', 'معالجة النصوص', 'إنشاء وتنسيق المستندات', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', 'جداول البيانات', 'إدخال البيانات والعمليات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', 'البرمجة الأساسية', 'التفكير المنطقي والخوارزميات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'الحاسب الآلي', 'الأمن الرقمي', 'سلامة الاستخدام والخصوصية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص');

  -- اختبار 1/5: اختبار تشخيصي — الحاسب الآلي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الحاسب الآلي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الحاسب الآلي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الحاسب الآلي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الحاسب الآلي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / التربية الفنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', 'الرسم والتلوين', 'تقنيات الرسم والألوان', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', 'التشكيل اليدوي', 'أعمال يدوية وإبداعية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', 'التصميم', 'مبادئ التصميم والتكوين', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', 'الفنون التطبيقية', 'تطبيقات فنية عملية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية الفنية', 'تاريخ الفن', 'مدارس فنية وتحليل أعمال', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية الفنية — التصميم',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية الفنية — التصميم',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي');

  -- اختبار 1/5: اختبار تشخيصي — التربية الفنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية الفنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية الفنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية الفنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية الفنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثاني المتوسط / التربية البدنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', 'اللياقة البدنية', 'تمارين القوة والمرونة والتحمل', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', 'المهارات الحركية', 'الجري والقفز والتنسيق', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', 'الألعاب الجماعية', 'قواعد اللعب والتعاون', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', 'الصحة والسلامة', 'الإحماء والتغذية السليمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثاني المتوسط', 'التربية البدنية', 'الرياضات الفردية', 'مهارات رياضية فردية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية');

  -- اختبار 1/5: اختبار تشخيصي — التربية البدنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثاني المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية البدنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثاني المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية البدنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثاني المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية البدنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثاني المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية البدنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثاني المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثاني المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثاني المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / الرياضيات ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'الأعداد والعمليات الحسابية', 'الجمع والطرح والضرب والقسمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'الكسور والأعداد العشرية', 'فهم وتحويل وعمليات على الكسور', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'النسب والتناسب', 'حل مسائل النسبة والتناسب', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'الهندسة والقياس', 'المحيط والمساحة والحجم والزوايا', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'الإحصاء والاحتمالات', 'قراءة الجداول والرسوم البيانية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'المعادلات والمتباينات', 'حل مسائل جبريّة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الرياضيات', 'الإحصاء الوصفي', 'الوسط الحسابي والوسيط والمنوال', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الرياضيات — النسب والتناسب',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الرياضيات — الإحصاء والاحتمالات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الرياضيات — المعادلات والمتباينات',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'المعادلات والمتباينات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الرياضيات — المعادلات والمتباينات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الرياضيات — الإحصاء الوصفي',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء الوصفي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الرياضيات — الإحصاء الوصفي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الأعداد والعمليات الحسابية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الرياضيات — الأعداد والعمليات الحسابية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الكسور والأعداد العشرية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الرياضيات — الكسور والأعداد العشرية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الرياضيات — النسب والتناسب',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'النسب والتناسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الرياضيات — النسب والتناسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الهندسة والقياس'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الرياضيات — الهندسة والقياس');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات' AND s.skill_name = 'الإحصاء والاحتمالات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الرياضيات — الإحصاء والاحتمالات');

  -- اختبار 1/5: اختبار تشخيصي — الرياضيات
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الرياضيات
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الرياضيات
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الرياضيات
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الرياضيات
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الرياضيات',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'الرياضيات'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الرياضيات'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الرياضيات')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / العلوم ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', 'الخلايا والكائنات الحية', 'بناء الكائنات الحية ووظائفها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', 'الطاقة والتحولات', 'أشكال الطاقة وتحولاتها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', 'المواد وخصائصها', 'حالات المادة وخصائصها الفيزيائية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', 'القوى والحركة', 'قوانين الحركة والقوى المؤثرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'العلوم', 'البيئة والتوازن', 'النظم البيئية والتوازن البيئي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — العلوم — الطاقة والتحولات',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — العلوم — المواد وخصائصها',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — العلوم — القوى والحركة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — العلوم — البيئة والتوازن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — العلوم — الطاقة والتحولات',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — العلوم — الطاقة والتحولات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — العلوم — المواد وخصائصها',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'المواد وخصائصها'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — العلوم — المواد وخصائصها');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — العلوم — القوى والحركة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'القوى والحركة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — العلوم — القوى والحركة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — العلوم — البيئة والتوازن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'البيئة والتوازن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — العلوم — البيئة والتوازن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الخلايا والكائنات الحية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — العلوم — الخلايا والكائنات الحية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — العلوم — الطاقة والتحولات',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم' AND s.skill_name = 'الطاقة والتحولات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — العلوم — الطاقة والتحولات');

  -- اختبار 1/5: اختبار تشخيصي — العلوم
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — العلوم
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — العلوم
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — العلوم
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — العلوم
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — العلوم',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'العلوم'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'العلوم'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'العلوم')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / لغتي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', 'القراءة والفهم', 'فهم النصوص واستخراج الأفكار', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', 'النحو والإعراب', 'قواعد اللغة والجملة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', 'الإملاء والكتابة', 'كتابة فقرات ونصوص صحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', 'البلاغة والتعبير', 'التشبيه والاستعارة والتعبير الأدبي', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'لغتي', 'المفردات والمعاني', 'توسيع الحصيلة اللغوية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — لغتي — القراءة والفهم',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — لغتي — النحو والإعراب',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — لغتي — الإملاء والكتابة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — لغتي — البلاغة والتعبير',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — لغتي — المفردات والمعاني',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — لغتي — القراءة والفهم',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — لغتي — النحو والإعراب',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — لغتي — النحو والإعراب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — لغتي — الإملاء والكتابة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'الإملاء والكتابة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — لغتي — الإملاء والكتابة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — لغتي — البلاغة والتعبير',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'البلاغة والتعبير'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — لغتي — البلاغة والتعبير');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — لغتي — المفردات والمعاني',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'المفردات والمعاني'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — لغتي — المفردات والمعاني');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — لغتي — القراءة والفهم',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'القراءة والفهم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — لغتي — القراءة والفهم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — لغتي — النحو والإعراب',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي' AND s.skill_name = 'النحو والإعراب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — لغتي — النحو والإعراب');

  -- اختبار 1/5: اختبار تشخيصي — لغتي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — لغتي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — لغتي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — لغتي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — لغتي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — لغتي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'لغتي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'لغتي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'لغتي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / اللغة الإنجليزية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', 'Reading Comprehension', 'فهم النصوص الإنجليزية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', 'Vocabulary', 'المفردات والعبارات الشائعة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', 'Grammar', 'الأزمنة والجمل البسيطة والمركبة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', 'Writing', 'كتابة جمل وفقرات قصيرة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'اللغة الإنجليزية', 'Listening & Speaking', 'الاستماع والمحادثة الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — اللغة الإنجليزية — Writing',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — اللغة الإنجليزية — Vocabulary');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Grammar'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — اللغة الإنجليزية — Grammar');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — اللغة الإنجليزية — Writing',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Writing'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — اللغة الإنجليزية — Writing');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Listening & Speaking'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — اللغة الإنجليزية — Listening & Speaking');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Reading Comprehension'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — اللغة الإنجليزية — Reading Comprehension');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية' AND s.skill_name = 'Vocabulary'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — اللغة الإنجليزية — Vocabulary');

  -- اختبار 1/5: اختبار تشخيصي — اللغة الإنجليزية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — اللغة الإنجليزية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — اللغة الإنجليزية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — اللغة الإنجليزية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — اللغة الإنجليزية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — اللغة الإنجليزية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'اللغة الإنجليزية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'اللغة الإنجليزية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'اللغة الإنجليزية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / الدراسات الإسلامية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', 'العقيدة', 'أركان الإيمان والتوحيد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', 'الفقه', 'الطهارة والصلاة والأحكام الأساسية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', 'الحديث', 'فهم الأحاديث النبوية وأحكامها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', 'السيرة النبوية', 'أحداث من حياة النبي ﷺ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الإسلامية', 'التجويد', 'أحكام التلاوة الصحيحة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الإسلامية — الفقه');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الحديث'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الإسلامية — الحديث');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'السيرة النبوية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الإسلامية — السيرة النبوية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'التجويد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الإسلامية — التجويد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'العقيدة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الإسلامية — العقيدة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية' AND s.skill_name = 'الفقه'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الإسلامية — الفقه');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الإسلامية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الإسلامية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الإسلامية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الإسلامية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الإسلامية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الإسلامية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'الدراسات الإسلامية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الإسلامية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الإسلامية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / الدراسات الاجتماعية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', 'الجغرافيا', 'الخريطة والتضاريس والمناخ', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', 'التاريخ', 'الأحداث التاريخية وتحليلها', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', 'المواطنة', 'الحقوق والواجبات والمشاركة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', 'الاقتصاد', 'مفاهيم الاحتياج والموارد', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الدراسات الاجتماعية', 'الثقافة الوطنية', 'الهوية والانتماء', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الدراسات الاجتماعية — التاريخ');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'المواطنة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الدراسات الاجتماعية — المواطنة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الاقتصاد'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الدراسات الاجتماعية — الاقتصاد');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الثقافة الوطنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الدراسات الاجتماعية — الثقافة الوطنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'الجغرافيا'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الدراسات الاجتماعية — الجغرافيا');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية' AND s.skill_name = 'التاريخ'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الدراسات الاجتماعية — التاريخ');

  -- اختبار 1/5: اختبار تشخيصي — الدراسات الاجتماعية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الدراسات الاجتماعية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الدراسات الاجتماعية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الدراسات الاجتماعية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الدراسات الاجتماعية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'الدراسات الاجتماعية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الدراسات الاجتماعية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الدراسات الاجتماعية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / الحاسب الآلي ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', 'أساسيات الحاسب', 'مكونات الجهاز والأنظمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', 'معالجة النصوص', 'إنشاء وتنسيق المستندات', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', 'جداول البيانات', 'إدخال البيانات والعمليات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', 'البرمجة الأساسية', 'التفكير المنطقي والخوارزميات البسيطة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'الحاسب الآلي', 'الأمن الرقمي', 'سلامة الاستخدام والخصوصية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — الحاسب الآلي — معالجة النصوص');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'جداول البيانات'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — الحاسب الآلي — جداول البيانات');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'البرمجة الأساسية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — الحاسب الآلي — البرمجة الأساسية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'الأمن الرقمي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — الحاسب الآلي — الأمن الرقمي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'أساسيات الحاسب'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — الحاسب الآلي — أساسيات الحاسب');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي' AND s.skill_name = 'معالجة النصوص'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — الحاسب الآلي — معالجة النصوص');

  -- اختبار 1/5: اختبار تشخيصي — الحاسب الآلي
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — الحاسب الآلي
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — الحاسب الآلي
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — الحاسب الآلي
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — الحاسب الآلي
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — الحاسب الآلي',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'الحاسب الآلي'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'الحاسب الآلي'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'الحاسب الآلي')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / التربية الفنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', 'الرسم والتلوين', 'تقنيات الرسم والألوان', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', 'التشكيل اليدوي', 'أعمال يدوية وإبداعية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', 'التصميم', 'مبادئ التصميم والتكوين', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', 'الفنون التطبيقية', 'تطبيقات فنية عملية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية الفنية', 'تاريخ الفن', 'مدارس فنية وتحليل أعمال', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية الفنية — التصميم',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية الفنية — التشكيل اليدوي');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية الفنية — التصميم',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التصميم'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية الفنية — التصميم');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الفنون التطبيقية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية الفنية — الفنون التطبيقية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'تاريخ الفن'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية الفنية — تاريخ الفن');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'الرسم والتلوين'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية الفنية — الرسم والتلوين');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية' AND s.skill_name = 'التشكيل اليدوي'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية الفنية — التشكيل اليدوي');

  -- اختبار 1/5: اختبار تشخيصي — التربية الفنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية الفنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية الفنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية الفنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية الفنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية الفنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'التربية الفنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية الفنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية الفنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- ── الثالث المتوسط / التربية البدنية ──
  INSERT INTO public.grade_subjects (grade, subject_name, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', v_creator)
  ON CONFLICT (grade, subject_name) DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', 'اللياقة البدنية', 'تمارين القوة والمرونة والتحمل', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', 'المهارات الحركية', 'الجري والقفز والتنسيق', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', 'الألعاب الجماعية', 'قواعد اللعب والتعاون', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', 'الصحة والسلامة', 'الإحماء والتغذية السليمة', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.skills (grade, subject_name, skill_name, description, created_by)
  VALUES ('الثالث المتوسط', 'التربية البدنية', 'الرياضات الفردية', 'مهارات رياضية فردية', v_creator)
  ON CONFLICT (grade, subject_name, skill_name) WHERE grade IS NOT NULL DO NOTHING;
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 1 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 1 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 1 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 1 % 4 = 0 THEN 'hard' WHEN 1 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 1 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 2 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية',
    CASE WHEN 2 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 2 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 2 % 4 = 0 THEN 'hard' WHEN 2 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 2 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 3 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 3 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 3 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 3 % 4 = 0 THEN 'hard' WHEN 3 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 3 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 4 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 4 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 4 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 4 % 4 = 0 THEN 'hard' WHEN 4 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 4 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 5 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 5 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 5 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 5 % 4 = 0 THEN 'hard' WHEN 5 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 5 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 6 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 6 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 6 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 6 % 4 = 0 THEN 'hard' WHEN 6 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 6 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 7 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية',
    CASE WHEN 7 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 7 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 7 % 4 = 0 THEN 'hard' WHEN 7 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 7 — التربية البدنية — المهارات الحركية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 8 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية',
    CASE WHEN 8 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 8 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 8 % 4 = 0 THEN 'hard' WHEN 8 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الألعاب الجماعية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 8 — التربية البدنية — الألعاب الجماعية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 9 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة',
    CASE WHEN 9 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 9 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 9 % 4 = 0 THEN 'hard' WHEN 9 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الصحة والسلامة'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 9 — التربية البدنية — الصحة والسلامة');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 10 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية',
    CASE WHEN 10 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 10 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 10 % 4 = 0 THEN 'hard' WHEN 10 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'الرياضات الفردية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 10 — التربية البدنية — الرياضات الفردية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 11 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية',
    CASE WHEN 11 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 11 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 11 % 4 = 0 THEN 'hard' WHEN 11 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'اللياقة البدنية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 11 — التربية البدنية — اللياقة البدنية');
  INSERT INTO public.questions (skill_id, type, question_text, options, correct_answer, difficulty, created_by)
  SELECT s.id,
    CASE WHEN 12 % 3 = 0 THEN 'TF'::public.question_type ELSE 'MCQ'::public.question_type END,
    '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية',
    CASE WHEN 12 % 3 = 0 THEN NULL ELSE '["أ","ب","ج","د"]'::jsonb END,
    CASE WHEN 12 % 3 = 0 THEN 'true' ELSE 'أ' END,
    CASE WHEN 12 % 4 = 0 THEN 'hard' WHEN 12 % 2 = 0 THEN 'medium' ELSE 'easy' END,
    v_creator
  FROM public.skills s
  WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية' AND s.skill_name = 'المهارات الحركية'
    AND NOT EXISTS (SELECT 1 FROM public.questions q WHERE q.skill_id = s.id AND q.question_text = '[بذر] سؤال 12 — التربية البدنية — المهارات الحركية');

  -- اختبار 1/5: اختبار تشخيصي — التربية البدنية
  v_strategy := 1;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار تشخيصي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    20,
    '2026',
    'الثالث المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (0 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '0')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (0 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 2/5: اختبار قصير — الوحدة الأولى — التربية البدنية
  v_strategy := 2;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار قصير — الوحدة الأولى — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    25,
    '2026',
    'الثالث المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (1 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '1')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (1 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 3/5: اختبار منتصف الفصل — التربية البدنية
  v_strategy := 3;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار منتصف الفصل — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    30,
    '2026',
    'الثالث المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (2 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '2')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (2 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 4/5: اختبار مراجعة شاملة — التربية البدنية
  v_strategy := 4;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار مراجعة شاملة — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    35,
    '2026',
    'الثالث المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (3 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '3')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (3 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  -- اختبار 5/5: اختبار نهائي — التربية البدنية
  v_strategy := 5;
  INSERT INTO public.exams (
    title, description, created_by, is_active, duration_min, academic_year,
    grade, subject_name
  ) VALUES (
    'اختبار نهائي — التربية البدنية',
    'seed:demo-exams-v1',
    v_creator,
    true,
    40,
    '2026',
    'الثالث المتوسط',
    'التربية البدنية'
  ) RETURNING id INTO v_exam_id;

  SELECT ARRAY(
    SELECT q.id FROM public.questions q
    JOIN public.skills s ON s.id = q.skill_id
    WHERE s.grade = 'الثالث المتوسط' AND s.subject_name = 'التربية البدنية'
    ORDER BY q.created_at, q.id
    LIMIT 5
  ) INTO v_qids;
  v_qcount := COALESCE(array_length(v_qids, 1), 0);

  FOR v_i IN 1..v_qcount LOOP
    INSERT INTO public.exam_questions (exam_id, question_id, order_index)
    VALUES (v_exam_id, v_qids[v_i], v_i - 1)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_student IN
    SELECT id, class_name, admission_number
    FROM public.students
    WHERE is_active = true AND grade = 'الثالث المتوسط'
    ORDER BY class_name, full_name
  LOOP
    v_participate := true;
    v_tier := abs(hashtext(v_student.id::text)) % 3;
    v_pattern := abs(hashtext(v_student.id::text || v_exam_id::text)) % 5;

    -- استراتيجية المشاركة والدرجات
    IF v_strategy = 1 THEN
      v_target_pct := CASE v_tier WHEN 0 THEN 0.88 + (abs(hashtext(v_student.admission_number)) % 12) / 100.0
        WHEN 1 THEN 0.58 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0
        ELSE 0.28 + (abs(hashtext(v_student.admission_number)) % 17) / 100.0 END;
    ELSIF v_strategy = 2 THEN
      v_class_bonus := CASE v_student.class_name WHEN 'أ' THEN 0.88 WHEN 'ب' THEN 0.72 WHEN 'ج' THEN 0.58 ELSE 0.42 END;
      v_target_pct := v_class_bonus + (abs(hashtext(v_student.admission_number || 'التربية البدنية')) % 10) / 100.0;
    ELSIF v_strategy = 3 THEN
      v_target_pct := 0.45 + (4 * 0.10) + (v_tier * 0.05) + (abs(hashtext(v_student.admission_number)) % 8) / 100.0;
      IF v_target_pct > 0.98 THEN v_target_pct := 0.98; END IF;
    ELSIF v_strategy = 4 THEN
      v_participate := (abs(hashtext(v_student.id::text || '4')) % 10) < 7;
      v_target_pct := 0.40 + (abs(hashtext(v_student.id::text || v_exam_id::text)) % 50) / 100.0;
    ELSE
      v_target_pct := CASE v_pattern
        WHEN 0 THEN 0.95 WHEN 1 THEN 0.52 WHEN 2 THEN 0.22 WHEN 3 THEN 0.68 ELSE 0.38 END;
      IF v_pattern = 4 AND (abs(hashtext(v_student.admission_number)) % 3) = 0 THEN
        v_participate := false;
      END IF;
    END IF;

    IF NOT v_participate OR v_qcount = 0 THEN
      CONTINUE;
    END IF;

    v_correct := LEAST(v_qcount, GREATEST(0, ROUND(v_target_pct * v_qcount)::INT));
    v_details := '[]'::jsonb;
    v_i := 0;

    FOR v_q IN
      SELECT q.id AS question_id, q.type, q.correct_answer, q.options, q.skill_id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = v_exam_id
      ORDER BY eq.order_index
    LOOP
      v_i := v_i + 1;
      IF v_strategy = 5 AND v_pattern = 3 THEN
        v_is_correct := (v_i % 2 = 1);
      ELSIF v_strategy = 5 AND v_pattern = 4 AND v_i > v_qcount - 2 THEN
        v_is_correct := false;
        v_answer := '';
      ELSIF v_i <= v_correct THEN
        v_is_correct := true;
      ELSE
        v_is_correct := false;
      END IF;

      IF v_is_correct THEN
        v_answer := v_q.correct_answer;
      ELSIF v_q.type = 'TF' THEN
        v_answer := CASE WHEN v_q.correct_answer = 'true' THEN 'false' ELSE 'true' END;
      ELSIF v_q.options IS NOT NULL AND jsonb_array_length(v_q.options) > 1 THEN
        v_answer := v_q.options->>1;
        IF v_answer = v_q.correct_answer THEN v_answer := v_q.options->>0; END IF;
      ELSE
        v_answer := 'ب';
      END IF;

      v_item := jsonb_build_object(
        'question_id', v_q.question_id,
        'student_answer', v_answer,
        'correct_answer', v_q.correct_answer,
        'is_correct', v_is_correct,
        'skill_id', v_q.skill_id
      );
      v_details := v_details || v_item;
    END LOOP;

    v_score := (SELECT COUNT(*) FROM jsonb_array_elements(v_details) e WHERE (e->>'is_correct')::boolean);
    v_submitted := NOW() - (4 * INTERVAL '4 days') - ((abs(hashtext(v_student.id::text)) % 48) * INTERVAL '1 hour');

    INSERT INTO public.exam_results (exam_id, student_id, score, max_score, details, submitted_at)
    VALUES (v_exam_id, v_student.id, v_score, v_qcount, v_details, v_submitted)
    ON CONFLICT (exam_id, student_id) DO UPDATE SET
      score = EXCLUDED.score,
      max_score = EXCLUDED.max_score,
      details = EXCLUDED.details,
      submitted_at = EXCLUDED.submitted_at;
  END LOOP;

  RAISE NOTICE 'تم إنشاء اختبارات البذرة بنجاح (3 صفوف × 9 مواد × 5 اختبارات)';
END $seed$;

COMMIT;
