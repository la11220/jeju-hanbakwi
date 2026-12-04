// GET /weather-data — 시안(public/scene-jeju.html)이 부르는 날씨.
// 시안은 정적 파일이라 서버 주소(환경변수)를 모릅니다. 그래서 같은 웹 주소의 이 길을 부르고,
// 여기서 lib/api.ts 로 FastAPI 서버의 /weather 를 받아 그대로 돌려줍니다. (scene-data 와 같은 방식)
import { ApiError, getWeather } from "@/lib/api";

// 요청마다 서버에서 새로 받아 옵니다. (빌드할 때 한 번 받아 굳히지 않음)
export const dynamic = "force-dynamic";

export async function GET() {
  try {
    return Response.json(await getWeather());
  } catch (error) {
    const message = error instanceof ApiError ? error.message : "알 수 없는 오류가 났어요.";
    // 시안은 이 응답이 실패하면 "날씨를 불러오지 못했어요"만 보여 주고 나머지는 그대로 둡니다.
    return Response.json({ error: message }, { status: 502 });
  }
}
