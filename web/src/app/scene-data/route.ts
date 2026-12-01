// GET /scene-data — 시안(public/scene-jeju.html)이 부르는 촬영지 목록.
// 시안은 정적 파일이라 서버 주소(환경변수)를 모릅니다. 그래서 같은 웹 주소의 이 길을 부르고,
// 여기서 lib/api.ts 로 FastAPI 서버를 불러 시안 모양으로 바꿔 돌려줍니다. (브라우저가 서버를 직접 부르지 않아 CORS 설정도 필요 없음)
import { ApiError, fetchSpots } from "@/lib/api";
import { toSceneSpots } from "@/lib/scene";

// 요청마다 서버에서 새로 받아 옵니다. (빌드할 때 한 번 받아 굳히지 않음)
export const dynamic = "force-dynamic";

export async function GET() {
  try {
    const { items } = await fetchSpots();
    return Response.json({ spots: toSceneSpots(items) });
  } catch (error) {
    const message = error instanceof ApiError ? error.message : "알 수 없는 오류가 났어요.";
    // 시안은 이 응답이 실패하면 화면에 들어 있는 데이터로 보여 줍니다.
    return Response.json({ error: message }, { status: 502 });
  }
}
