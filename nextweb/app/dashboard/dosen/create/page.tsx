"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";
import Link from "next/link";

export default function CreateDosenPage() {

  const router = useRouter();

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

  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {

    e.preventDefault();
    setLoading(true);

    const token = Cookies.get("token");

    const body = {
      ...formData,
      pangkat_id: formData.pangkat_id ? Number(formData.pangkat_id) : null,
      jenis_kelamin: formData.jenis_kelamin === ""
        ? null
        : Number(formData.jenis_kelamin),
      kelompok_bidang_keahlian_id: formData.kelompok_bidang_keahlian_id
        ? Number(formData.kelompok_bidang_keahlian_id)
        : null,
      user_id: formData.user_id ? Number(formData.user_id) : null,
      program_studi_id: formData.program_studi_id
        ? Number(formData.program_studi_id)
        : null,
    };

    try {

      const res = await fetch(
        `${process.env.NEXT_PUBLIC_API_URL}/dosen`,
        {
          method: "POST",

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

        alert("Data dosen berhasil ditambahkan!");

        router.push("/dashboard/dosen");
        router.refresh();

      } else {

        console.error("Error Laravel:", json);

        const messages = Object.values(json)
          .flat()
          .filter((value) => typeof value === "string")
          .join("\n");

        alert(messages || "Gagal menambahkan data dosen");

      }

    } catch (error) {

      console.error(error);
      alert("Terjadi kesalahan saat menghubungi server");

    } finally {

      setLoading(false);

    }

  };

  const inputClass =
    "mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500";

  const labelClass =
    "block text-sm font-medium text-gray-700";

  return (

    <div className="max-w-3xl mx-auto bg-white p-6 rounded-lg shadow-sm border border-gray-200">

      <h1 className="text-2xl font-bold text-gray-800 mb-6">
        Tambah Dosen
      </h1>

      <form onSubmit={handleSubmit} className="space-y-4">

        {/* NIDN */}
        <div>
          <label className={labelClass}>NIDN</label>
          <input
            type="text"
            maxLength={10}
            value={formData.nidn}
            onChange={(e) => setFormData({
              ...formData,
              nidn: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan NIDN"
          />
        </div>

        {/* NIP */}
        <div>
          <label className={labelClass}>NIP</label>
          <input
            type="text"
            maxLength={18}
            value={formData.nip}
            onChange={(e) => setFormData({
              ...formData,
              nip: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan NIP"
          />
        </div>

        {/* Nama */}
        <div>
          <label className={labelClass}>Nama Lengkap</label>
          <input
            type="text"
            value={formData.nama_lengkap}
            onChange={(e) => setFormData({
              ...formData,
              nama_lengkap: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan nama lengkap"
          />
        </div>

        {/* TMT */}
        <div>
          <label className={labelClass}>TMT</label>
          <input
            type="date"
            value={formData.tmt}
            onChange={(e) => setFormData({
              ...formData,
              tmt: e.target.value,
            })}
            className={inputClass}
          />
        </div>

        {/* Pangkat */}
        <div>
          <label className={labelClass}>Pangkat ID</label>
          <input
            type="number"
            min="1"
            value={formData.pangkat_id}
            onChange={(e) => setFormData({
              ...formData,
              pangkat_id: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan ID pangkat"
          />
        </div>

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

        {/* Foto */}
        <div>
          <label className={labelClass}>Foto</label>
          <input
            type="text"
            value={formData.foto}
            onChange={(e) => setFormData({
              ...formData,
              foto: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan path atau URL foto"
          />
        </div>

        {/* Kelompok Bidang Keahlian */}
        <div>
          <label className={labelClass}>
            Kelompok Bidang Keahlian ID
          </label>
          <input
            type="number"
            min="1"
            value={formData.kelompok_bidang_keahlian_id}
            onChange={(e) => setFormData({
              ...formData,
              kelompok_bidang_keahlian_id: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan ID kelompok keahlian"
          />
        </div>

        {/* Keahlian */}
        <div>
          <label className={labelClass}>Keahlian</label>
          <textarea
            value={formData.keahlian}
            onChange={(e) => setFormData({
              ...formData,
              keahlian: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan bidang keahlian"
            rows={3}
          />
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

        {/* User ID */}
        <div>
          <label className={labelClass}>User ID</label>
          <input
            type="number"
            min="1"
            value={formData.user_id}
            onChange={(e) => setFormData({
              ...formData,
              user_id: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan User ID"
          />
        </div>

        {/* Program Studi */}
        <div>
          <label className={labelClass}>Program Studi ID</label>
          <input
            type="number"
            min="1"
            value={formData.program_studi_id}
            onChange={(e) => setFormData({
              ...formData,
              program_studi_id: e.target.value,
            })}
            className={inputClass}
            placeholder="Masukkan ID program studi"
          />
        </div>

        {/* Tombol */}
        <div className="flex space-x-3 pt-4">

          <button
            type="submit"
            disabled={loading}
            className="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 disabled:bg-blue-300"
          >
            {loading ? "Menyimpan..." : "Simpan Data"}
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