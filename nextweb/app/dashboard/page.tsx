import { cookies } from "next/headers";
import { redirect } from "next/navigation";

type User = {
  id: number;
  name: string;
  email: string;
};

function isUser(data: unknown): data is User {
  if (typeof data !== "object" || data === null) {
    return false;
  }

  const user = data as Record<string, unknown>;

  return (
    typeof user.id === "number" &&
    typeof user.name === "string" &&
    typeof user.email === "string"
  );
}

export default async function DashboardPage() {
  const cookieStore = await cookies();

  // Mengambil token autentikasi
  const token = cookieStore.get("token")?.value;

  // Mengambil informasi pengguna
  const userCookie = cookieStore.get("user_info")?.value;

  // Memeriksa cookie
  if (!token || !userCookie) {
    redirect("/login");
  }

  let user: User;

  try {
    const parsedUser: unknown = JSON.parse(userCookie);

    if (!isUser(parsedUser)) {
      redirect("/login");
    }

    user = parsedUser;
  } catch {
    redirect("/login");
  }

  return (
    <div className="rounded-xl border border-gray-200 bg-white p-8 shadow-sm">

      {/* Header Dashboard */}
      <div className="mb-6">
        <p className="text-sm font-medium text-blue-600">
          DASHBOARD
        </p>

        <h2 className="mt-2 text-3xl font-bold text-gray-800">
          Selamat Datang, {user.name}!
        </h2>

        <p className="mt-2 text-gray-500">
          Ini adalah halaman beranda dashboard Anda.
        </p>
      </div>

      {/* Informasi Pengguna */}
      <div className="rounded-lg border border-gray-200 bg-gray-50 p-5">

        <h3 className="mb-4 text-lg font-semibold text-gray-800">
          Informasi Pengguna
        </h3>

        <div className="space-y-3">

          {/* ID Pengguna */}
          <div>
            <p className="text-sm text-gray-500">
              ID Pengguna
            </p>

            <p className="font-medium text-gray-800">
              {user.id}
            </p>
          </div>

          {/* Nama Pengguna */}
          <div>
            <p className="text-sm text-gray-500">
              Nama
            </p>

            <p className="font-medium text-gray-800">
              {user.name}
            </p>
          </div>

          {/* Email Pengguna */}
          <div>
            <p className="text-sm text-gray-500">
              Email
            </p>

            <p className="font-medium text-gray-800">
              {user.email}
            </p>
          </div>

        </div>
      </div>

    </div>
  );
}