import Link from "next/link";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import DeleteButton from "./components/DeleteButton";

// Tipe data Dosen
interface Dosen {
  id: number;
  nidn: string | null;
  nip: string | null;
  nama_lengkap: string | null;
  tmt: string | null;
  jenis_kelamin: boolean | null;
  keahlian: string | null;
  jabatan_fungsional: string | null;
  status: string | null;
}

// Mengambil seluruh data dosen dari Laravel API
async function getDosens(): Promise<Dosen[]> {
  const cookieStore = await cookies();
  const token = cookieStore.get("token")?.value;

  if (!token) {
    redirect("/login");
  }

  const apiUrl = process.env.NEXT_PUBLIC_API_URL;

  if (!apiUrl) {
    throw new Error("NEXT_PUBLIC_API_URL belum dikonfigurasi.");
  }

  const baseUrl = `${apiUrl.replace(/\/+$/, "")}/dosen`;

  const semuaDosen: Dosen[] = [];

  let halaman = 1;
  let totalHalaman = 1;

  do {
    const res = await fetch(
      `${baseUrl}?per_page=10000&page=${halaman}`,
      {
        method: "GET",
        headers: {
          Authorization: `Bearer ${token}`,
          Accept: "application/json",
        },
        cache: "no-store",
      }
    );

    if (res.status === 401) {
      redirect("/login");
    }

    if (!res.ok) {
      throw new Error(
        `Gagal mengambil data dosen (HTTP ${res.status})`
      );
    }

    const json = await res.json();

    // Mengambil data dosen pada halaman saat ini
    const dataDosen: Dosen[] = json.data?.data || [];

    semuaDosen.push(...dataDosen);

    // Mengambil jumlah seluruh halaman dari Laravel
    totalHalaman = Number(json.data?.last_page || 1);

    halaman++;
  } while (halaman <= totalHalaman);

  return semuaDosen;
}

// Ikon tambah
function PlusIcon() {
  return (
    <svg
      className="h-5 w-5"
      fill="none"
      stroke="currentColor"
      viewBox="0 0 24 24"
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth={2}
        d="M12 5v14m-7-7h14"
      />
    </svg>
  );
}

// Ikon dosen
function UsersIcon() {
  return (
    <svg
      className="h-7 w-7"
      fill="none"
      stroke="currentColor"
      viewBox="0 0 24 24"
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth={1.8}
        d="M17 20h5v-2a4 4 0 00-5-3.87M9 20H2v-2a4 4 0 015-3.87M16 3.13a4 4 0 010 7.75M8 3.13a4 4 0 000 7.75M12 14a4 4 0 100-8 4 4 0 000 8z"
      />
    </svg>
  );
}

// Ikon edit
function EditIcon() {
  return (
    <svg
      className="h-4 w-4"
      fill="none"
      stroke="currentColor"
      viewBox="0 0 24 24"
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth={2}
        d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5M18.5 2.5a2 2 0 013 3L12 15l-4 1 1-4 9.5-9.5z"
      />
    </svg>
  );
}

// Halaman Data Dosen
export default async function DosenPage() {
  const dosens = await getDosens();

  return (
    <div className="min-h-screen bg-slate-50 p-4 sm:p-6 lg:p-8">
      <div className="mx-auto max-w-[1600px] space-y-6">

        {/* HEADER HALAMAN */}
        <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
          <div>
            <div className="flex items-center gap-2 text-sm text-slate-500">
              <Link
                href="/dashboard"
                className="transition hover:text-blue-600"
              >
                Dashboard
              </Link>

              <span>/</span>

              <span className="font-medium text-blue-600">
                Data Dosen
              </span>
            </div>

            <h1 className="mt-2 text-2xl font-bold tracking-tight text-slate-800 sm:text-3xl">
              Data Dosen
            </h1>

            <p className="mt-2 text-sm text-slate-500">
              Kelola dan lihat informasi seluruh dosen yang terdaftar.
            </p>
          </div>

          {/* TOMBOL TAMBAH */}
          <Link
            href="/dashboard/dosen/create"
            className="inline-flex items-center justify-center gap-2 rounded-xl bg-blue-600 px-5 py-3 text-sm font-semibold text-white shadow-lg shadow-blue-600/20 transition hover:-translate-y-0.5 hover:bg-blue-700"
          >
            <PlusIcon />
            Tambah Dosen
          </Link>
        </div>

        {/* KARTU STATISTIK */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-2">

          {/* TOTAL DOSEN */}
          <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition hover:shadow-md">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-500">
                  Total Dosen
                </p>

                <h2 className="mt-2 text-3xl font-bold text-slate-800">
                  {dosens.length}
                </h2>

                <p className="mt-2 text-xs text-slate-400">
                  Jumlah dosen terdaftar
                </p>
              </div>

              <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-blue-50 text-blue-600">
                <UsersIcon />
              </div>
            </div>
          </div>

          {/* STATUS SISTEM */}
          <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition hover:shadow-md">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-500">
                  Status Sistem
                </p>

                <h2 className="mt-2 text-2xl font-bold text-emerald-600">
                  Terhubung
                </h2>

                <p className="mt-2 text-xs text-slate-400">
                  Data berhasil dimuat dari server
                </p>
              </div>

              <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-emerald-50 text-emerald-600">
                <svg
                  className="h-7 w-7"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M9 12l2 2 4-4m6 0a9 9 0 11-18 0 9 9 0 0118 0z"
                  />
                </svg>
              </div>
            </div>
          </div>
        </div>

        {/* DAFTAR DOSEN */}
        <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">

          {/* JUDUL TABEL */}
          <div className="flex flex-col justify-between gap-3 border-b border-slate-100 px-6 py-5 sm:flex-row sm:items-center">
            <div>
              <h2 className="text-lg font-bold text-slate-800">
                Daftar Dosen
              </h2>

              <p className="mt-1 text-sm text-slate-500">
                Informasi dosen yang tersimpan dalam sistem.
              </p>
            </div>

            <span className="w-fit rounded-full bg-blue-50 px-4 py-2 text-xs font-semibold text-blue-600">
              {dosens.length} Dosen
            </span>
          </div>

          {/* TABEL */}
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-100">

              {/* HEADER KOLOM */}
              <thead className="bg-slate-50">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                    No.
                  </th>

                  <th className="px-6 py-4 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                    NIDN
                  </th>

                  <th className="px-6 py-4 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                    NIP
                  </th>

                  <th className="px-6 py-4 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                    Nama Lengkap
                  </th>

                  <th className="px-6 py-4 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                    Jabatan Fungsional
                  </th>

                  <th className="px-6 py-4 text-center text-xs font-bold uppercase tracking-wider text-slate-500">
                    Status
                  </th>

                  <th className="px-6 py-4 text-center text-xs font-bold uppercase tracking-wider text-slate-500">
                    Aksi
                  </th>
                </tr>
              </thead>

              {/* ISI TABEL */}
              <tbody className="divide-y divide-slate-100">
                {dosens.map((dosen, index) => (
                  <tr
                    key={dosen.id}
                    className="transition duration-150 hover:bg-blue-50/50"
                  >

                    {/* NOMOR */}
                    <td className="whitespace-nowrap px-6 py-5 text-sm text-slate-500">
                      {index + 1}
                    </td>

                    {/* NIDN */}
                    <td className="whitespace-nowrap px-6 py-5">
                      <span className="rounded-lg bg-slate-100 px-3 py-1.5 text-sm font-semibold text-slate-700">
                        {dosen.nidn || "-"}
                      </span>
                    </td>

                    {/* NIP */}
                    <td className="whitespace-nowrap px-6 py-5 text-sm text-slate-600">
                      {dosen.nip || "-"}
                    </td>

                    {/* NAMA */}
                    <td className="whitespace-nowrap px-6 py-5">
                      <div className="flex items-center gap-3">
                        <div className="flex h-10 w-10 items-center justify-center rounded-full bg-blue-100 text-sm font-bold uppercase text-blue-700">
                          {dosen.nama_lengkap?.charAt(0) || "-"}
                        </div>

                        <div>
                          <p className="text-sm font-semibold text-slate-800">
                            {dosen.nama_lengkap || "-"}
                          </p>

                          <p className="mt-1 text-xs text-slate-400">
                            Dosen
                          </p>
                        </div>
                      </div>
                    </td>

                    {/* JABATAN */}
                    <td className="whitespace-nowrap px-6 py-5 text-sm text-slate-600">
                      {dosen.jabatan_fungsional || "-"}
                    </td>

                    {/* STATUS */}
                    <td className="whitespace-nowrap px-6 py-5 text-center">
                      <span
                        className={`inline-flex rounded-full px-3 py-1.5 text-xs font-semibold ${
                          dosen.status?.toLowerCase() === "aktif"
                            ? "bg-emerald-50 text-emerald-700"
                            : "bg-slate-100 text-slate-600"
                        }`}
                      >
                        {dosen.status || "-"}
                      </span>
                    </td>

                    {/* AKSI */}
                    <td className="whitespace-nowrap px-6 py-5">
                      <div className="flex items-center justify-center gap-2">

                        {/* EDIT */}
                        <Link
                          href={`/dashboard/dosen/${dosen.id}/edit`}
                          className="inline-flex items-center gap-1.5 rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-600 transition hover:border-blue-600 hover:bg-blue-600 hover:text-white"
                        >
                          <EditIcon />
                          Edit
                        </Link>

                        {/* HAPUS */}
                        <div className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-xs font-semibold text-red-600 transition hover:bg-red-100">
                          <DeleteButton id={dosen.id} />
                        </div>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>

            {/* DATA KOSONG */}
            {dosens.length === 0 && (
              <div className="flex flex-col items-center justify-center px-6 py-16 text-center">
                <div className="flex h-16 w-16 items-center justify-center rounded-full bg-slate-100 text-slate-500">
                  <UsersIcon />
                </div>

                <h3 className="mt-4 text-lg font-semibold text-slate-700">
                  Belum Ada Data Dosen
                </h3>

                <p className="mt-2 max-w-sm text-sm text-slate-500">
                  Belum ada dosen yang terdaftar. Silakan tambahkan data dosen baru.
                </p>

                <Link
                  href="/dashboard/dosen/create"
                  className="mt-5 inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-blue-700"
                >
                  <PlusIcon />
                  Tambah Dosen
                </Link>
              </div>
            )}
          </div>

          {/* FOOTER TABEL */}
          {dosens.length > 0 && (
            <div className="border-t border-slate-100 bg-slate-50 px-6 py-4">
              <p className="text-xs text-slate-500">
                Menampilkan{" "}
                <span className="font-semibold text-slate-700">
                  {dosens.length}
                </span>{" "}
                data dosen.
              </p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}