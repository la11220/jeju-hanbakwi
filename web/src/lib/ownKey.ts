// 본인 Gemini 키를 이 브라우저 탭(sessionStorage)에만 보관합니다.
// 서버에는 저장하지 않고, 챗봇을 부를 때만 헤더로 실어 보냅니다. 탭을 닫으면 사라집니다.
// (localStorage 에 두면 오래 가지만, 이 사이트의 다른 스크립트가 읽을 수 있는 시간이 길어져서 쓰지 않습니다)
const NAME = "gemini_own_key";

type Store = Pick<Storage, "getItem" | "setItem" | "removeItem">;

function defaultStore(): Store | null {
  try {
    return typeof sessionStorage === "undefined" ? null : sessionStorage;
  } catch {
    return null; // 저장소가 막힌 브라우저(시크릿 모드 설정 등)
  }
}

// 키가 바뀌면 화면(useSyncExternalStore)에 알리려고 구독자를 둡니다.
const listeners = new Set<() => void>();
export function subscribeOwnKey(listener: () => void): () => void {
  listeners.add(listener);
  return () => void listeners.delete(listener);
}
const notify = () => listeners.forEach((l) => l());

export function loadOwnKey(store: Store | null = defaultStore()): string | null {
  try {
    return store?.getItem(NAME) || null;
  } catch {
    return null;
  }
}

export function saveOwnKey(key: string, store: Store | null = defaultStore()): void {
  try {
    store?.setItem(NAME, key);
  } catch {
    // 저장하지 못하면 키를 보관할 곳이 없어 다시 입력해야 합니다.
  }
  notify();
}

export function clearOwnKey(store: Store | null = defaultStore()): void {
  try {
    store?.removeItem(NAME);
  } catch {
    // 지울 수 없으면 할 일이 없습니다.
  }
  notify();
}
