"use client";

import { useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";

interface LoginResponse {
  token?: string;
  access_token?: string;
  user?: {
    id?: number;
    name?: string;
    email?: string;
  };
  data?: {
    token?: string;
    access_token?: string;
    user?: {
      id?: number;
      name?: string;
      email?: string;
    };
  };
  message?: string;
}

export default function LoginPage() {
  const router = useRouter();

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState("");

  const handleLogin = async (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();

    if (loading) return;

    setLoading(true);
    setErrorMsg("");

    try {
      const apiUrl = process.env.NEXT_PUBLIC_API_URL;

      if (!apiUrl) {
        throw new Error("Alamat API belum diatur.");
      }

      const response = await fetch(
        `${apiUrl.replace(/\/+$/, "")}/login`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Accept: "application/json",
          },
          body: JSON.stringify({
            email: email.trim(),
            password,
          }),
        }
      );

      const data: LoginResponse = await response.json();

      if (!response.ok) {
        throw new Error(
          data.message || "Email atau password salah."
        );
      }

      // Mengambil token dari beberapa kemungkinan format respons.
      const token =
        data.access_token ||
        data.token ||
        data.data?.access_token ||
        data.data?.token;

      if (!token) {
        console.error("Respons API:", data);

        throw new Error(
          "Token tidak ditemukan dalam respons backend."
        );
      }

      // Mengambil informasi pengguna.
      const user =
        data.user ||
        data.data?.user ||
        {
          email: email.trim(),
        };

      // Pengaturan cookie.
      const cookieOptions = {
        expires: 1,
        path: "/",
        sameSite: "lax" as const,
        secure: window.location.protocol === "https:",
      };

      // Menyimpan JWT.
      Cookies.set("token", token, cookieOptions);

      // Menyimpan informasi pengguna.
      Cookies.set(
        "user_info",
        JSON.stringify({
          id: user.id || 0,
          name: user.name || "Pengguna",
          email: user.email || email.trim(),
        }),
        cookieOptions
      );

      // Memastikan token tersimpan.
      if (!Cookies.get("token")) {
        throw new Error("Token gagal disimpan.");
      }

      // Masuk ke Dashboard.
      router.replace("/dashboard");

    } catch (error: unknown) {
      if (error instanceof Error) {
        setErrorMsg(error.message);
      } else {
        setErrorMsg("Terjadi kesalahan saat login.");
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <main
      style={{
        minHeight: "100vh",
        display: "flex",
        justifyContent: "center",
        alignItems: "center",
        backgroundColor: "#f3f4f6",
        padding: "20px",
      }}
    >
      <div
        style={{
          backgroundColor: "#ffffff",
          padding: "32px",
          borderRadius: "12px",
          boxShadow: "0 4px 12px rgba(0,0,0,0.1)",
          width: "100%",
          maxWidth: "400px",
          boxSizing: "border-box",
        }}
      >
        <h1
          style={{
            fontSize: "28px",
            fontWeight: "bold",
            textAlign: "center",
            marginBottom: "24px",
            color: "#111827",
          }}
        >
          Login Sistem
        </h1>

        {errorMsg && (
          <p
            role="alert"
            style={{
              backgroundColor: "#fee2e2",
              color: "#b91c1c",
              padding: "12px",
              borderRadius: "6px",
              marginBottom: "16px",
              overflowWrap: "anywhere",
            }}
          >
            {errorMsg}
          </p>
        )}

        <form onSubmit={handleLogin}>
          <div style={{ marginBottom: "16px" }}>
            <label
              htmlFor="email"
              style={{
                display: "block",
                marginBottom: "8px",
                color: "#374151",
              }}
            >
              Email
            </label>

            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="admin@example.com"
              autoComplete="username"
              required
              style={{
                width: "100%",
                boxSizing: "border-box",
                padding: "12px",
                border: "1px solid #d1d5db",
                borderRadius: "6px",
                color: "#111827",
              }}
            />
          </div>

          <div style={{ marginBottom: "24px" }}>
            <label
              htmlFor="password"
              style={{
                display: "block",
                marginBottom: "8px",
                color: "#374151",
              }}
            >
              Password
            </label>

            <input
              id="password"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Masukkan password"
              autoComplete="current-password"
              required
              style={{
                width: "100%",
                boxSizing: "border-box",
                padding: "12px",
                border: "1px solid #d1d5db",
                borderRadius: "6px",
                color: "#111827",
              }}
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            style={{
              width: "100%",
              padding: "12px",
              border: "none",
              borderRadius: "6px",
              backgroundColor: loading ? "#93c5fd" : "#2563eb",
              color: "#ffffff",
              fontWeight: "bold",
              cursor: loading ? "not-allowed" : "pointer",
            }}
          >
            {loading ? "Memproses..." : "Masuk"}
          </button>
        </form>
      </div>
    </main>
  );
}