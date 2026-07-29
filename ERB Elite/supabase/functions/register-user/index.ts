// Supabase Edge Function: register-user
// Public registration — parent and student roles only.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const PUBLIC_ROLES = ['parent', 'student'] as const;

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
      { auth: { autoRefreshToken: false, persistSession: false } }
    );

    const body = await req.json();
    const {
      email,
      password,
      full_name,
      role,
      admission_number,
      grade,
      class_name,
    } = body;

    if (!email || !password || !full_name || !role) {
      return new Response(
        JSON.stringify({ error: 'الحقول المطلوبة: البريد، كلمة المرور، الاسم، الدور' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    if (!PUBLIC_ROLES.includes(role)) {
      return new Response(
        JSON.stringify({
          error: 'التسجيل العام متاح لأولياء الأمور والطلاب فقط. حسابات الموظفين تُنشأ من الإدارة.',
        }),
        { status: 403, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    if (password.length < 8) {
      return new Response(
        JSON.stringify({ error: 'كلمة المرور يجب أن تكون 8 أحرف على الأقل' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    if (role === 'student' && (!admission_number || !grade || !class_name)) {
      return new Response(
        JSON.stringify({ error: 'للطلاب: رقم القيد والصف والفصل مطلوبة' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    const { data, error } = await supabaseAdmin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name, role },
    });

    if (error) throw error;

    const userId = data.user.id;

    await supabaseAdmin
      .from('users')
      .update({ is_first_login: false })
      .eq('id', userId);

    if (role === 'student') {
      const { error: studentErr } = await supabaseAdmin.from('students').upsert(
        {
          user_id: userId,
          admission_number,
          full_name,
          grade,
          class_name,
        },
        { onConflict: 'admission_number' }
      );
      if (studentErr) throw studentErr;
    }

    await supabaseAdmin.from('audit_logs').insert({
      user_id: userId,
      action: 'USER_REGISTERED',
      entity: 'users',
      entity_id: userId,
      metadata: { email, role, self_registered: true },
    });

    return new Response(
      JSON.stringify({ user: data.user }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : 'حدث خطأ غير متوقع';
    return new Response(
      JSON.stringify({ error: message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }
});
