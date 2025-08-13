"use client";

import { useEffect } from "react";
import { useSearchParams, usePathname, useRouter } from "next/navigation";

type AutoRotateProps = {
  /** URL to navigate to next */
  nextUrl: string;
};

export default function AutoRotate({ nextUrl }: AutoRotateProps) {
  const searchParams = useSearchParams();
  const router = useRouter();
  const pathname = usePathname();

  useEffect(() => {
    const secParam = searchParams.get("rotate");
    if (!secParam) return;
    const seconds = Number(secParam);
    if (!Number.isFinite(seconds) || seconds <= 0) return;
    const id = setTimeout(() => {
      const qs = searchParams.toString();
      const hasQs = qs.length > 0;
      const url = hasQs ? `${nextUrl}?${qs}` : nextUrl;
      router.replace(url);
    }, seconds * 1000);
    return () => clearTimeout(id);
  }, [searchParams, router, pathname, nextUrl]);

  return null;
}

