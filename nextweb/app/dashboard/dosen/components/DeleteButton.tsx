"use client";

import Cookies from "js-cookie";
import { useRouter } from "next/navigation";

export default function DeleteButton({
  id,
}: {
  id: number;
}) {

  const router = useRouter();

  const handleDelete = async () => {

    const konfirmasi = confirm(
      "Apakah kamu yakin ingin menghapus data dosen ini?"
    );

    if (!konfirmasi) return;

    const token = Cookies.get("token");

    try {

      const res = await fetch(
        `${process.env.NEXT_PUBLIC_API_URL}/dosen/${id}`,
        {
          method: "DELETE",

          headers: {
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },
        }
      );

      const json = await res.json();

      if (res.ok && json.status !== false) {

        alert("Data dosen berhasil dihapus!");

        router.refresh();

      } else {

        alert(json.message || "Gagal menghapus data dosen");

      }

    } catch (error) {

      console.error(error);

      alert("Terjadi kesalahan saat menghapus data");

    }

  };

  return (

    <button
      onClick={handleDelete}
      className="text-red-600 hover:text-red-900"
    >
      Hapus
    </button>

  );

}