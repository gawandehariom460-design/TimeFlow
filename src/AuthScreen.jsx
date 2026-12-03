import { useEffect, useState } from 'react';
import { Activity, ArrowLeft, Mail, ShieldCheck } from 'lucide-react';

export default function AuthScreen({ supabase, setupRequired = false, initialError = '' }) {
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [step, setStep] = useState('email');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(initialError);
  const [notice, setNotice] = useState('');
  const [cooldown, setCooldown] = useState(0);

  useEffect(() => {
    if (!cooldown) return undefined;
    const timer = window.setInterval(() => setCooldown((value) => Math.max(0, value - 1)), 1000);
    return () => window.clearInterval(timer);
  }, [cooldown]);

  async function sendCode(event) {
    event.preventDefault();
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail || busy || cooldown) return;
    setBusy(true);
    setError('');
    setNotice('');
    try {
      const { error: authError } = await supabase.auth.signInWithOtp({
        email: normalizedEmail,
        options: { shouldCreateUser: true },
      });
      if (authError) throw authError;
    } catch {
      setBusy(false);
      setError('We could not send a code. Check the email address and try again shortly.');
      return;
    }
    setBusy(false);
    setEmail(normalizedEmail);
    setStep('code');
    setCooldown(60);
    setNotice('Check your inbox for a 6-digit sign-in code. It may take a minute to arrive.');
  }

  async function verifyCode(event) {
    event.preventDefault();
    const token = code.replace(/\D/g, '').slice(0, 6);
    if (token.length !== 6 || busy) return;
    setBusy(true);
    setError('');
    try {
      const { error: authError } = await supabase.auth.verifyOtp({ email, token, type: 'email' });
      if (authError) throw authError;
    } catch {
      setBusy(false);
      setError('That code is invalid or expired. Request a new code and try again.');
      setCode('');
      return;
    }
    setBusy(false);
    setNotice('Signed in. Loading your private workspace.');
  }

  return (
    <main className="auth-shell">
      <section className="auth-card" aria-labelledby="auth-title">
        <div className="auth-brand"><span className="brand-mark"><Activity size={19} /></span><span>timeflow</span></div>
        <div className="auth-icon"><ShieldCheck size={22} /></div>
        <div className="section-kicker">YOUR PRIVATE PLANNING SPACE</div>
        <h1 id="auth-title">{setupRequired ? 'Connect your database' : step === 'email' ? 'Welcome to TimeFlow' : 'Check your email'}</h1>
        {setupRequired ? (
          <div className="auth-message" role="status">
            <p>TimeFlow needs its Supabase project URL and publishable key before sign-in can work.</p>
            <p>Add <code>VITE_SUPABASE_URL</code> and <code>VITE_SUPABASE_PUBLISHABLE_KEY</code> to the GitHub repository's Actions variables, then redeploy.</p>
            <p>Use only the publishable/anon key here. Never put a service-role or secret key in this website.</p>
          </div>
        ) : step === 'email' ? (
          <>
            <p className="auth-copy">Sign in or create an account with a one-time code sent to your email.</p>
            <form className="auth-form" onSubmit={sendCode}>
              <label className="field-label" htmlFor="auth-email">Email address</label>
              <div className="auth-input-wrap"><Mail size={17} /><input id="auth-email" type="email" autoComplete="email" required maxLength={254} value={email} onChange={(event) => setEmail(event.target.value)} placeholder="you@example.com" /></div>
              <button className="primary-btn auth-submit" disabled={busy || cooldown}>{busy ? 'Sending code.' : 'Email me a sign-in code'}</button>
            </form>
          </>
        ) : (
          <>
            <p className="auth-copy">Enter the 6-digit code sent to <b>{email}</b>.</p>
            <form className="auth-form" onSubmit={verifyCode}>
              <label className="field-label" htmlFor="auth-code">One-time code</label>
              <input className="otp-input" id="auth-code" type="text" inputMode="numeric" autoComplete="one-time-code" pattern="[0-9]{6}" maxLength={6} required value={code} onChange={(event) => setCode(event.target.value.replace(/\D/g, '').slice(0, 6))} placeholder="000000" />
              <button className="primary-btn auth-submit" disabled={busy || code.length !== 6}>{busy ? 'Verifying.' : 'Verify code and sign in'}</button>
              <button className="auth-back" type="button" onClick={() => { setStep('email'); setError(''); setNotice(''); setCode(''); }}><ArrowLeft size={15} /> Use a different email</button>
              <button className="auth-resend" type="button" disabled={busy || cooldown > 0} onClick={sendCode}>{cooldown ? `Send another code in ${cooldown}s` : 'Send a new code'}</button>
            </form>
          </>
        )}
        {error && <p className="auth-error" role="alert">{error}</p>}
        {notice && <p className="auth-notice" role="status">{notice}</p>}
        <p className="auth-privacy">Your planner data is stored in your account. Other signed-in users cannot read it.</p>
      </section>
    </main>
  );
}

