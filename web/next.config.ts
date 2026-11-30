import type { NextConfig } from "next";

// 교재용으로 설정을 최소로 유지합니다.
const nextConfig: NextConfig = {
  // Tailwind CSS v4 를 Turbopack 에서 처리하는 설정 (create-next-app 이 만들어 준 그대로)
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
  // 첫 화면 주소(/)에서 시안(public/scene-jeju.html)을 보여 줍니다.
  // 주소창은 / 그대로 두려고 이동(redirect)이 아니라 바꿔 읽기(rewrite)를 씁니다.
  // beforeFiles: app/page.tsx 보다 먼저 적용해야 시안이 나옵니다.
  async rewrites() {
    return {
      beforeFiles: [{ source: "/", destination: "/scene-jeju.html" }],
      afterFiles: [],
      fallback: [],
    };
  },
};

export default nextConfig;
