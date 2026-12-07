"use client";
// /admin — 관리자 화면. 구글 로그인 → 관리자 이메일이면 여행지·사용자 탭. 아니면 안내만 보여 줍니다.
// 메뉴를 숨기는 것이 아니라, 서버(/admin-api → FastAPI)가 실제로 막습니다.
import { useEffect, useState } from "react";
import { signOutGoogle } from "@/lib/api";
import { useAdminSession } from "@/hooks/useAdmin";
import { btnOutline, btnPrimary, card } from "@/components/ui";
import { Loading } from "@/components/States";
import { SpotAdmin } from "@/components/admin/SpotAdmin";
import { UserAdmin } from "@/components/admin/UserAdmin";

const LOGIN_ERRORS: Record<string, string> = {
  login: "구글 로그인에 실패했어요. 다시 시도해 주세요.",
  config: "로그인 설정이 아직 없어요.",
};

export default function AdminPage() {
  const { session, recheck } = useAdminSession();
  const [tab, setTab] = useState<"spots" | "users">("spots");
  const [loginError, setLoginError] = useState<string | null>(null);

  useEffect(() => {
    // 구글에서 돌아오며 붙은 오류 표시(?error=login)를 읽습니다. 주소창에서 바로 지웁니다.
    const code = new URLSearchParams(window.location.search).get("error");
    if (!code) return;
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setLoginError(LOGIN_ERRORS[code] ?? "로그인하지 못했어요.");
    window.history.replaceState(null, "", "/admin");
  }, []);

  const signOut = async () => {
    await signOutGoogle();
    recheck();
  };

  if (session.state === "loading") return <Loading text="관리자 확인 중이에요..." />;

  if (session.state === "anon") {
    return (
      <section className={`${card} mx-auto flex max-w-md flex-col items-center gap-4 p-6 text-center`}>
        <h1 className="text-xl font-bold">관리자 화면</h1>
        <p className="text-sm text-muted">관리자 이메일로 구글 로그인을 해 주세요.</p>
        {loginError && <p role="alert" className="text-sm text-red-600">{loginError}</p>}
        <a href="/auth/google/start" className={btnPrimary}>구글로 로그인</a>
      </section>
    );
  }

  if (session.state === "forbidden") {
    return (
      <section className={`${card} mx-auto flex max-w-md flex-col items-center gap-4 p-6 text-center`}>
        <h1 className="text-xl font-bold">관리자 계정이 아니에요</h1>
        <p className="text-sm text-muted">이 계정으로는 관리자 화면을 쓸 수 없어요.</p>
        <button type="button" className={btnOutline} onClick={signOut}>로그아웃</button>
      </section>
    );
  }

  if (session.state === "error") {
    return (
      <section role="alert" className="flex flex-col items-center gap-3 py-16 text-center">
        <p>{session.message}</p>
        <button type="button" className={btnOutline} onClick={recheck}>다시 시도</button>
      </section>
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-xl font-bold">관리자 화면</h1>
          <p className="text-sm text-muted">{session.email ?? ""}</p>
        </div>
        <button type="button" className={btnOutline} onClick={signOut}>로그아웃</button>
      </header>

      <div role="tablist" aria-label="관리 메뉴" className="flex gap-2">
        {([["spots", "여행지"], ["users", "사용자"]] as const).map(([key, label]) => (
          <button
            key={key}
            role="tab"
            type="button"
            aria-selected={tab === key}
            onClick={() => setTab(key)}
            className={tab === key ? btnPrimary : btnOutline}
          >
            {label}
          </button>
        ))}
      </div>

      {tab === "spots" ? <SpotAdmin /> : <UserAdmin adminId={session.id} />}
    </div>
  );
}
