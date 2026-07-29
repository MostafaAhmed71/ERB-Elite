// Supabase Edge Function: create-user
// Called by the Principal to create new users server-side
// using the service_role key (not exposed to the client).

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    // Create a Supabase client with the service_role key
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
      { auth: { autoRefreshToken: false, persistSession: false } }
    );

    // Verify the caller is a principal
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: { user: caller } } = await supabaseAdmin.auth.getUser(
      authHeader.replace('Bearer ', '')
    );

    if (!caller) {
      return new Response(JSON.stringify({ error: 'Invalid token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Check if caller is a principal
    const { data: callerProfile } = await supabaseAdmin
      .from('users')
      .select('role')
      .eq('id', caller.id)
      .single();

    if (
      callerProfile?.role !== 'principal' &&
      callerProfile?.role !== 'admin' &&
      callerProfile?.role !== 'activity_leader'
    ) {
      return new Response(
        JSON.stringify({ error: 'غير مصرح: فقط مدير المدرسة أو رائد النشاط يمكنه إنشاء المستخدمين' }),
        {
          status: 403,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      );
    }

    // Parse request body
    const { email, password, full_name, role, is_first_login } = await req.json();

    if (!email || !password || !full_name || !role) {
      return new Response(
        JSON.stringify({ error: 'Missing required fields: email, password, full_name, role' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    const forceFirstLogin = is_first_login === true;

    // Create the user
    const { data, error } = await supabaseAdmin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name, role, is_first_login: forceFirstLogin },
    });

    if (error) throw error;

    await supabaseAdmin
      .from('users')
      .update({ is_first_login: forceFirstLogin })
      .eq('id', data.user.id)
      .then(({ error: profileErr }) => {
        if (profileErr) console.warn('is_first_login update skipped:', profileErr.message);
      });

    // Log the action
    await supabaseAdmin.from('audit_logs').insert({
      user_id: caller.id,
      action: 'USER_CREATED',
      entity: 'users',
      entity_id: data.user.id,
      metadata: { email, role, created_by: caller.id },
    });

    return new Response(
      JSON.stringify({ user: data.user }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Unknown error';
    return new Response(
      JSON.stringify({ error: message }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});
