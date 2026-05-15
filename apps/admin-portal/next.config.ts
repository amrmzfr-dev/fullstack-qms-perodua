import type { NextConfig } from "next";

const config: NextConfig = {
  async rewrites() {
    return [{ source: "/api/:path*", destination: "http://localhost:80/api/:path*" }];
  }
};

export default config;
