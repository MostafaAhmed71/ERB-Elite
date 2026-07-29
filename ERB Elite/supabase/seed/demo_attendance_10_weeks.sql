-- =============================================================
-- حضور تجريبي — 10 أسابيع (50 يوم دراسي)
-- الفترة: 2026-04-12 → 2026-06-18
-- أنماط: ممتاز | جيد | متوسط | متابعة | ضعيف
-- يُوزَّع الطلاب على الأنماط حسب معرّف الطالب (ثابت لكل طالب)
-- =============================================================

-- حذف سجلات الحضور السابقة في نفس الفترة (اختياري)
DELETE FROM public.attendance
WHERE date >= '2026-04-12'::date
  AND date <= '2026-06-18'::date;

DO $$
DECLARE
  v_student RECORD;
  v_day DATE;
  v_pattern INTEGER;
  v_roll INTEGER;
  v_status public.attendance_status;
  v_inserted INTEGER := 0;
  v_students INTEGER := 0;
BEGIN
  FOR v_student IN
    SELECT id, full_name, grade, class_name
    FROM public.students
    WHERE is_active = true
    ORDER BY grade, class_name, full_name
  LOOP
    v_students := v_students + 1;
    v_pattern := abs(hashtext(v_student.id::text)) % 5;

    FOREACH v_day IN ARRAY ARRAY[
      '2026-04-12'::date,
      '2026-04-13'::date,
      '2026-04-14'::date,
      '2026-04-15'::date,
      '2026-04-16'::date,
      '2026-04-19'::date,
      '2026-04-20'::date,
      '2026-04-21'::date,
      '2026-04-22'::date,
      '2026-04-23'::date,
      '2026-04-26'::date,
      '2026-04-27'::date,
      '2026-04-28'::date,
      '2026-04-29'::date,
      '2026-04-30'::date,
      '2026-05-03'::date,
      '2026-05-04'::date,
      '2026-05-05'::date,
      '2026-05-06'::date,
      '2026-05-07'::date,
      '2026-05-10'::date,
      '2026-05-11'::date,
      '2026-05-12'::date,
      '2026-05-13'::date,
      '2026-05-14'::date,
      '2026-05-17'::date,
      '2026-05-18'::date,
      '2026-05-19'::date,
      '2026-05-20'::date,
      '2026-05-21'::date,
      '2026-05-24'::date,
      '2026-05-25'::date,
      '2026-05-26'::date,
      '2026-05-27'::date,
      '2026-05-28'::date,
      '2026-05-31'::date,
      '2026-06-01'::date,
      '2026-06-02'::date,
      '2026-06-03'::date,
      '2026-06-04'::date,
      '2026-06-07'::date,
      '2026-06-08'::date,
      '2026-06-09'::date,
      '2026-06-10'::date,
      '2026-06-11'::date,
      '2026-06-14'::date,
      '2026-06-15'::date,
      '2026-06-16'::date,
      '2026-06-17'::date,
      '2026-06-18'::date
    ]
    LOOP
      v_roll := abs(hashtext(v_student.id::text || v_day::text)) % 100;

      v_status := CASE v_pattern
        WHEN 0 THEN
          CASE
            WHEN v_roll < 92 THEN 'present'::public.attendance_status
            WHEN v_roll < 97 THEN 'late'::public.attendance_status
            ELSE 'absent'::public.attendance_status
          END
        WHEN 1 THEN
          CASE
            WHEN v_roll < 82 THEN 'present'::public.attendance_status
            WHEN v_roll < 92 THEN 'late'::public.attendance_status
            ELSE 'absent'::public.attendance_status
          END
        WHEN 2 THEN
          CASE
            WHEN v_roll < 72 THEN 'present'::public.attendance_status
            WHEN v_roll < 85 THEN 'late'::public.attendance_status
            ELSE 'absent'::public.attendance_status
          END
        WHEN 3 THEN
          CASE
            WHEN v_roll < 58 THEN 'present'::public.attendance_status
            WHEN v_roll < 75 THEN 'late'::public.attendance_status
            ELSE 'absent'::public.attendance_status
          END
        ELSE
          CASE
            WHEN v_roll < 42 THEN 'present'::public.attendance_status
            WHEN v_roll < 60 THEN 'late'::public.attendance_status
            ELSE 'absent'::public.attendance_status
          END
      END;

      INSERT INTO public.attendance (student_id, date, status, note)
      VALUES (
        v_student.id,
        v_day,
        v_status,
        CASE v_pattern
          WHEN 0 THEN 'نمط ممتاز'
          WHEN 1 THEN 'نمط جيد'
          WHEN 2 THEN 'نمط متوسط'
          WHEN 3 THEN 'نمط متابعة'
          ELSE 'نمط ضعيف'
        END
      )
      ON CONFLICT (student_id, date) DO UPDATE SET
        status = EXCLUDED.status,
        note = EXCLUDED.note;
      v_inserted := v_inserted + 1;
    END LOOP;
  END LOOP;

  RAISE NOTICE 'تم توليد/تحديث % سجل حضور لـ % طالب (% أيام دراسي × طالب)',
    v_inserted, v_students, 50;
END $$;

-- ملخص سريع حسب الصف
SELECT
  s.grade,
  s.class_name,
  COUNT(*) FILTER (WHERE a.status = 'present') AS حاضر,
  COUNT(*) FILTER (WHERE a.status = 'late') AS متأخر,
  COUNT(*) FILTER (WHERE a.status = 'absent') AS غائب,
  COUNT(*) AS الإجمالي
FROM public.attendance a
JOIN public.students s ON s.id = a.student_id
WHERE a.date >= '2026-04-12'::date
  AND a.date <= '2026-06-18'::date
GROUP BY s.grade, s.class_name
ORDER BY s.grade, s.class_name;
