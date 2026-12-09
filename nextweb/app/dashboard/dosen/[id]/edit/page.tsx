"use client";

import { useEffect, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import Cookies from "js-cookie";
import Link from "next/link";

export default function EditDosenPage() {

  const router = useRouter();
  const params = useParams();
  const id = params.id as string;

  const [formData, setFormData] = useState({
    nidn: "",
    nip: "",
    tmt: "",
    nama_lengkap: "",
    pangkat_id: "",
    jenis_kelamin: "",
    foto: "",
    kelompok_bidang_keahlian_id: "",
    keahlian: "",
    jabatan_fungsional: "",
    status: "",
    user_id: "",
    program_studi_id: "",
  });

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);

  // Mengambil data dosen
  useEffect(() => {

    const getDosen = async () => {

      const token = Cookies.get("token");

      try {

        const res = await fetch(
          `${process.env.NEXT_PUBLIC_API_URL}/dosen/${id}`,
          {
            headers: {
              Authorization: `Bearer ${token}`,
              Accept: "application/json",
            },
          }
        );

        const json = await res.json();

        if (!res.ok) {
          throw new Error(
            json.message || "Gagal mengambil data dosen"
          );
        }

        const dosen = json.data;

        setFormData({
          nidn: dosen.nidn || "",
          nip: dosen.nip || "",
          tmt: dosen.tmt ? dosen.tmt.substring(0, 10) : "",
          nama_lengkap: dosen.nama_lengkap || "",
          pangkat_id: dosen.pangkat_id?.toString() || "",
          jenis_kelamin:
            dosen.jenis_kelamin === null
              ? ""
              : dosen.jenis_kelamin
                ? "1"
                : "0",
          foto: dosen.foto || "",
          kelompok_bidang_keahlian_id:
            dosen.kelompok_bidang_keahlian_id?.toString() || "",
          keahlian: dosen.keahlian || "",
          jabatan_fungsional: dosen.jabatan_fungsional || "",
          status: dosen.status || "",
          user_id: dosen.user_id?.toString() || "",
          program_studi_id: dosen.program_studi_id?.toString() || "",
        });

      } catch (error) {

        console.error(error);

        alert(
          error instanceof Error
            ? error.message
            : "Gagal mengambil data dosen"
        );

      } finally {

        setLoading(false);

      }

    };

    getDosen();

  }, [id]);

  // Mengirim perubahan data
  const handleSubmit = async (e: React.FormEvent) => {

    e.preventDefault();
    setSaving(true);

    const token = Cookies.get("token");

    const body = {
      ...formData,
      pangkat_id: formData.pangkat_id ? Number(formData.pangkat_id) : null,
      jenis_kelamin: formData.jenis_kelamin === ""
        ? null
        : Number(formData.jenis_kelamin),
      kelompok_bidang_keahlian_id:
        formData.kelompok_bidang_keahlian_id
          ? Number(formData.kelompok_bidang_keahlian_id)
          : null,
      user_id: formData.user_id ? Number(formData.user_id) : null,
      program_studi_id: formData.program_studi_id
        ? Number(formData.program_studi_id)
        : null,
    };

    try {

      const res = await fetch(
        `${process.env.NEXT_PUBLIC_API_URL}/dosen/${id}`,
        {
          method: "PUT",

          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },

          body: JSON.stringify(body),
        }
      );

      const json = await res.json();

      if (res.ok && json.status !== false) {

        alert("Data dosen berhasil diperbarui!");

        router.push("/dashboard/dosen");
        router.refresh();

      } else {

        console.error("Error Laravel:", json);

        const messages = Object.values(json)
          .flat()
          .filter((value) => typeof value === "string")
          .join("\n");

        alert(messages || "Gagal memperbarui data dosen");

      }

    } catch (error) {

      console.error(error);
      alert("Terjadi kesalahan saat menghubungi server");

    } finally {

      setSaving(false);

    }

  };

  const inputClass =
    "mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500";

  const labelClass =
    "block text-sm font-medium text-gray-700";

  if (loading) {
    return (
      <div className="text-center p-6 text-gray-800">
        Memuat data dosen...
      </div>
    );
  }

  return (

    <div className="max-w-3xl mx-auto bg-white p-6 rounded-lg shadow-sm border border-gray-200">

      <h1 className="text-2xl font-bold text-gray-800 mb-6">
        Edit Dosen
      </h1>

      <form onSubmit={handleSubmit} className="space-y-4">

        {Object.entries({
          nidn: "NIDN",
          nip: "NIP",
          nama_lengkap: "Nama Lengkap",
          tmt: "TMT",
          pangkat_id: "Pangkat ID",
          foto: "Foto",
          kelompok_bidang_keahlian_id: "Kelompok Bidang Keahlian ID",
          keahlian: "Keahlian",
          user_id: "User ID",
          program_studi_id: "Program Studi ID",
        }).map(([key, label]) => (

          <div key={key}>

            <label className={labelClass}>
              {label}
            </label>

            <input
              type={
                key === "tmt"
                  ? "date"
                  : key.endsWith("_id")
                    ? "number"
                    : "text"
              }
              maxLength={key === "nidn" ? 10 : key === "nip" ? 18 : undefined}
              value={formData[key as keyof typeof formData]}
              onChange={(e) => setFormData({
                ...formData,
                [key]: e.target.value,
              })}
              className={inputClass}
            />

          </div>

        ))}

        {/* Jenis Kelamin */}
        <div>
          <label className={labelClass}>Jenis Kelamin</label>

          <select
            value={formData.jenis_kelamin}
            onChange={(e) => setFormData({
              ...formData,
              jenis_kelamin: e.target.value,
            })}
            className={inputClass}
          >
            <option value="">Pilih Jenis Kelamin</option>
            <option value="1">Laki-laki</option>
            <option value="0">Perempuan</option>
          </select>
        </div>

        {/* Jabatan */}
        <div>
          <label className={labelClass}>Jabatan Fungsional</label>

          <select
            value={formData.jabatan_fungsional}
            onChange={(e) => setFormData({
              ...formData,
              jabatan_fungsional: e.target.value,
            })}
            className={inputClass}
          >
            <option value="">Pilih Jabatan</option>
            <option value="tenaga pengajar">Tenaga Pengajar</option>
            <option value="asisten ahli">Asisten Ahli</option>
            <option value="lektor">Lektor</option>
            <option value="lektor kepala">Lektor Kepala</option>
            <option value="guru besar">Guru Besar</option>
          </select>
        </div>

        {/* Status */}
        <div>
          <label className={labelClass}>Status</label>

          <select
            value={formData.status}
            onChange={(e) => setFormData({
              ...formData,
              status: e.target.value,
            })}
            className={inputClass}
          >
            <option value="">Pilih Status</option>
            <option value="aktif">Aktif</option>
            <option value="cuti">Cuti</option>
            <option value="ijin belajar">Ijin Belajar</option>
            <option value="tugas di instansi lain">
              Tugas di Instansi Lain
            </option>
          </select>
        </div>

        {/* Tombol */}
        <div className="flex space-x-3 pt-4">

          <button
            type="submit"
            disabled={saving}
            className="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 disabled:bg-blue-300"
          >
            {saving ? "Menyimpan..." : "Simpan Perubahan"}
          </button>

          <Link
            href="/dashboard/dosen"
            className="bg-gray-200 text-gray-700 px-4 py-2 rounded-md hover:bg-gray-300"
          >
            Batal
          </Link>

        </div>

      </form>

    </div>
  );
}