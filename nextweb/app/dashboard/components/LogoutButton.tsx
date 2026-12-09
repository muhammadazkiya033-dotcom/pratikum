"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";

export default function LogoutButton() {
const router = useRouter();

const [isLoggingOut, setIsLoggingOut] = useState(false);

const handleLogout = async () => {
if (isLoggingOut) return;


setIsLoggingOut(true);

try {
  const token = Cookies.get("token");

  if (token) {
    const apiUrl = process.env.NEXT_PUBLIC_API_URL;

    if (!apiUrl) {
      throw new Error("Alamat API belum dikonfigurasi.");
    }

    const response = await fetch(`${apiUrl}/logout`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: "application/json",
      },
    });

    if (!response.ok) {
      console.error(
        "Permintaan logout ke Laravel gagal:",
        response.status
      );
    }
  }
} catch (error) {
  console.error("Gagal menghubungi server saat logout:", error);
} finally {
  Cookies.remove("token", { path: "/" });

  router.replace("/login");
  router.refresh();
}


};

return ( <button
   type="button"
   onClick={handleLogout}
   disabled={isLoggingOut}
   className="rounded-md bg-red-50 px-4 py-2 text-sm font-medium text-red-600 transition hover:bg-red-100 disabled:cursor-not-allowed disabled:opacity-50"
 >
{isLoggingOut ? "Keluar..." : "Logout"} </button>
);
}
