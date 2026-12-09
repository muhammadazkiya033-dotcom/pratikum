import Link from "next/link";
import LogoutButton from "./components/LogoutButton";

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="flex min-h-screen bg-gray-100">

      {/* Sidebar */}
      <aside className="flex w-64 flex-col bg-slate-900 text-white">

        <div className="border-b border-slate-700 p-6">
          <h2 className="text-2xl font-bold text-blue-400">
            Sistem Kampus
          </h2>

          <p className="mt-2 text-sm text-slate-400">
            Panel Administrasi
          </p>
        </div>

        <nav className="mt-4 flex-1 space-y-2 px-4">

          {/* Beranda */}
          <Link
            href="/dashboard"
            className="block rounded-lg px-4 py-3 transition hover:bg-slate-800"
          >
            Beranda
          </Link>

          {/* Profil */}
          <Link
            href="/dashboard/profil"
            className="block rounded-lg px-4 py-3 transition hover:bg-slate-800"
          >
            Profil Pengguna
          </Link>

          {/* Menu Dosen */}
          <Link
            href="/dashboard/dosen"
            className="block rounded-lg px-4 py-3 transition hover:bg-slate-800"
          >
            Dosen
          </Link>

          {/* Menu Mahasiswa */}
          <Link
            href="/dashboard/mahasiswa"
            className="block rounded-lg px-4 py-3 transition hover:bg-slate-800"
          >
            Mahasiswa
          </Link>

        </nav>

        <div className="border-t border-slate-700 p-4 text-sm text-slate-400">
          Sistem Informasi Kampus
        </div>

      </aside>

      {/* Konten Utama */}
      <div className="flex min-w-0 flex-1 flex-col">

        {/* Navbar */}
        <header className="flex h-16 items-center justify-between border-b bg-white px-8 shadow-sm">

          <h1 className="font-semibold text-gray-700">
            Panel Administrasi
          </h1>

          <LogoutButton />

        </header>

        {/* Konten Halaman */}
        <main className="flex-1 overflow-y-auto p-8">
          {children}
        </main>

      </div>

    </div>
  );
}