"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";
import Link from "next/link";

export default function CreateMahasiswaPage() {

  const router = useRouter();

  const [formData, setFormData] = useState({
    nim: "",
    nama: "",
    program_studi_id: "1",
    email: "",
    nomor_hp: "",
    jenis_kelamin: "1",
    tempat_lahir: "",
    tanggal_lahir: "",
    golongan_darah: "",
  });

  const [loading, setLoading] = useState(false);

  // Mengirim data mahasiswa
  const handleSubmit = async (e: React.FormEvent) => {

    e.preventDefault();

    setLoading(true);

    const token = Cookies.get("token");

    try {

      const res = await fetch(
        `${process.env.NEXT_PUBLIC_API_URL}/mahasiswa`,
        {
          method: "POST",

          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },

          body: JSON.stringify({
            nim: formData.nim,
            nama: formData.nama,
            program_studi_id: Number(formData.program_studi_id),
            email: formData.email,
            nomor_hp: formData.nomor_hp,
            jenis_kelamin: Number(formData.jenis_kelamin),
            tempat_lahir: formData.tempat_lahir,
            tanggal_lahir: formData.tanggal_lahir,
            golongan_darah: formData.golongan_darah || null,
          }),
        }
      );

      const json = await res.json();

      if (res.ok && json.status !== false) {

        alert("Data mahasiswa berhasil ditambahkan!");

        router.push("/dashboard/mahasiswa");
        router.refresh();

      } else {

        console.error("Error Laravel:", json);

        if (json.errors) {

          const messages = Object.values(json.errors)
            .flat()
            .join("\n");

          alert("Validasi gagal:\n" + messages);

        } else {

          const messages = Object.values(json)
            .flat()
            .filter((value) => typeof value === "string")
            .join("\n");

          alert(messages || "Gagal menambahkan data mahasiswa");

        }

      }

    } catch (error) {

      console.error(error);

      alert("Terjadi kesalahan saat menghubungi server");

    } finally {

      setLoading(false);

    }

  };

  return (

    <div className="max-w-2xl mx-auto bg-white p-6 rounded-lg shadow-sm border border-gray-200">

      <h1 className="text-2xl font-bold text-gray-800 mb-6">
        Tambah Mahasiswa
      </h1>

      <form onSubmit={handleSubmit} className="space-y-4">

        {/* NIM */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            NIM
          </label>

          <input
            type="text"
            required
            maxLength={13}
            value={formData.nim}
            onChange={(e) =>
              setFormData({ ...formData, nim: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Nama */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Nama Lengkap
          </label>

          <input
            type="text"
            required
            maxLength={100}
            value={formData.nama}
            onChange={(e) =>
              setFormData({ ...formData, nama: e.target.value })
            }
          className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Program Studi */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Program Studi ID
          </label>

          <input
            type="number"
            required
            min="1"
            value={formData.program_studi_id}
            onChange={(e) =>
              setFormData({
                ...formData,
                program_studi_id: e.target.value,
              })
            }
           className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />

          <p className="text-xs text-gray-500 mt-1">
            Masukkan ID program studi yang tersedia di database.
          </p>
        </div>

        {/* Email */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Email
          </label>

          <input
            type="email"
            required
            value={formData.email}
            onChange={(e) =>
              setFormData({ ...formData, email: e.target.value })
            }
          className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Nomor HP */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Nomor HP
          </label>

          <input
            type="text"
            required
            maxLength={15}
            value={formData.nomor_hp}
            onChange={(e) =>
              setFormData({ ...formData, nomor_hp: e.target.value })
            }
          className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Jenis Kelamin */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Jenis Kelamin
          </label>

          <select
            required
            value={formData.jenis_kelamin}
            onChange={(e) =>
              setFormData({
                ...formData,
                jenis_kelamin: e.target.value,
              })
            }
           className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option value="1">Laki-laki</option>
            <option value="0">Perempuan</option>
          </select>
        </div>

        {/* Tempat Lahir */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Tempat Lahir
          </label>

          <input
            type="text"
            required
            value={formData.tempat_lahir}
            onChange={(e) =>
              setFormData({
                ...formData,
                tempat_lahir: e.target.value,
              })
            }
           className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Tanggal Lahir */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Tanggal Lahir
          </label>

          <input
            type="date"
            required
            value={formData.tanggal_lahir}
            onChange={(e) =>
              setFormData({
                ...formData,
                tanggal_lahir: e.target.value,
              })
            }
         className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>

        {/* Golongan Darah */}
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Golongan Darah
          </label>

          <select
            value={formData.golongan_darah}
            onChange={(e) =>
              setFormData({
                ...formData,
                golongan_darah: e.target.value,
              })
            }
          className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option value="">Pilih Golongan Darah</option>
            <option value="A">A</option>
            <option value="B">B</option>
            <option value="AB">AB</option>
            <option value="O">O</option>
          </select>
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
            href="/dashboard/mahasiswa"
            className="bg-gray-200 text-gray-700 px-4 py-2 rounded-md hover:bg-gray-300"
          >
            Batal
          </Link>

        </div>

      </form>

    </div>

  );

}
