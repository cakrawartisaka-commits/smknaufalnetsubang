/* ==========================================================================
   SMA Nusantara Cendekia — Interactive Application Script (ES6 Vanilla JS)
   ========================================================================== */

(() => {
  'use strict';

  const STORAGE_KEY = 'ns_ppdb_records_v1';
  let apiAvailable = false;
  let csrfToken = '';
  let currentSettings = {
    school_name: 'SMA Nusantara Cendekia',
    npsn: '20108842'
  };

  /* ---------- Utilities ---------- */
  const $ = (sel, ctx = document) => ctx.querySelector(sel);
  const $$ = (sel, ctx = document) => Array.from(ctx.querySelectorAll(sel));

  function escapeHtml(value) {
    return String(value ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function showToast(message) {
    const container = $('#toast-container');
    if (!container) return;
    const toast = document.createElement('div');
    toast.className = 'toast';
    toast.textContent = message;
    container.appendChild(toast);
    window.setTimeout(() => {
      toast.style.opacity = '0';
      toast.style.transform = 'translateY(8px)';
      toast.style.transition = 'opacity 0.25s ease, transform 0.25s ease';
      window.setTimeout(() => toast.remove(), 260);
    }, 3600);
  }

  /* ---------- Seed Data ---------- */
  let FACILITIES = [
    {
      title: 'Laboratorium Sains & Robotika',
      category: 'akademik',
      label: 'Akademik',
      image: 'assets/facility-lab.jpg',
      desc: 'Laboratorium fisika, kimia, biologi molekuler, dan bengkel robotika modern berstandar riset pelajar.'
    },
    {
      title: 'Perpustakaan Digital Dua Lantai',
      category: 'akademik',
      label: 'Akademik',
      image: 'assets/facility-library.jpg',
      desc: 'Koleksi 18.000+ buku cetak dan e-book, ruang diskusi kolaboratif, serta akses jurnal ilmiah internasional.'
    },
    {
      title: 'Auditorium & Gedung Seni',
      category: 'seni',
      label: 'Seni & Aula',
      image: 'assets/facility-auditorium.jpg',
      desc: 'Ruang pertunjukan berkapasitas 650 kursi dengan tata akustik kayu untuk seminar, orkestra, dan teater.'
    },
    {
      title: 'Gelanggang Olahraga Terpadu',
      category: 'olahraga',
      label: 'Olahraga',
      image: 'assets/facility-sports.jpg',
      desc: 'Lapangan basket indoor berlantai kayu, arena bulu tangkis, dan lintasan lari outdoor yang asri.'
    },
    {
      title: 'Smart Classroom & Studio Multimedia',
      category: 'akademik',
      label: 'Akademik',
      image: 'assets/hero-campus.jpg',
      desc: 'Ruang kelas interaktif dengan papan pintar, pendingin ruangan, pencahayaan alami, dan studio podcast.'
    },
    {
      title: 'Taman Belajar & Amphitheater',
      category: 'seni',
      label: 'Seni & Aula',
      image: 'assets/hero-campus.jpg',
      desc: 'Halaman hijau tropis di tengah kampus untuk diskusi santai, klub literasi, dan pertunjukan akustik.'
    }
  ];

  let ACHIEVEMENTS = [
    {
      category: 'akademik',
      medal: 'Medali Emas',
      year: '2026',
      title: 'Olimpiade Sains Nasional (OSN) Fisika',
      desc: 'Meraih peringkat pertama kategori eksperimen dan teori tingkat nasional.',
      winner: 'Rafi Pratama Putra — XII STEM 1'
    },
    {
      category: 'teknologi',
      medal: 'Juara 1',
      year: '2026',
      title: 'ASEAN Youth Robotics Challenge',
      desc: 'Inovasi robot pemilah sampah pintar berbasis visi komputer.',
      winner: 'Tim Robotika Nusantara (3 Siswa)'
    },
    {
      category: 'seni',
      medal: 'Best Speaker',
      year: '2026',
      title: 'National Schools Debating Championship',
      desc: 'Menjuarai babak final debat parlementer bahasa Inggris tingkat nasional.',
      winner: 'Alya Kirana & Tim Debat'
    },
    {
      category: 'olahraga',
      medal: 'Juara 1',
      year: '2025',
      title: 'Kejuaraan Basket Antar-SMA DKI Jakarta',
      desc: 'Tampil tak terkalahkan sepanjang musim kompetisi pelajar regional.',
      winner: 'Tim Basket Putra Nusantara'
    },
    {
      category: 'akademik',
      medal: 'Medali Perak',
      year: '2025',
      title: 'International Olympiad in Informatics',
      desc: 'Berhasil menyelesaikan persoalan algoritmik tingkat dunia mewakili Indonesia.',
      winner: 'Bagas Adhitama — XI STEM 2'
    },
    {
      category: 'seni',
      medal: 'Gold Award',
      year: '2025',
      title: 'Festival Paduan Suara Pelajar Asia',
      desc: 'Penampilan aransemen lagu daerah Nusantara yang memukau juri internasional.',
      winner: 'Nusantara Choir Ensemble'
    }
  ];

  let TEACHERS = [
    { name: 'Dr. Ratna Sari, M.Si.', field: 'Sains & Tech', role: 'Koordinator STEM & Fisika', bio: 'Pembina OSN Fisika dengan 16 tahun pengalaman riset pendidikan sains.' },
    { name: 'Ir. Dimas Nugroho, M.Kom.', field: 'Sains & Tech', role: 'Guru Informatika & Robotika', bio: 'Membimbing tim AI & pemrograman kompetitif tingkat nasional.' },
    { name: 'Drs. Budi Santoso, M.E.', field: 'Sosial', role: 'Ketua Program Ekonomi & Bisnis', bio: 'Inisiator inkubator kewirausahaan dan literasi finansial pelajar.' },
    { name: 'Siti Rahmawati, S.Pd., M.A.', field: 'Bahasa & Seni', role: 'Kepala Program Bilingual', bio: 'Alumnus beasiswa luar negeri, fokus pada Bahasa Inggris akademik.' },
    { name: 'Dr. Maya Puspita, M.Pd.', field: 'Sains & Tech', role: 'Guru Biologi Molekuler', bio: 'Pembimbing Karya Ilmiah Remaja dan riset bioteknologi terapan.' },
    { name: 'Hendra Gunawan, S.H., M.H.', field: 'Sosial', role: 'Guru PPKn & Tata Negara', bio: 'Pembina Model United Nations serta komunitas kepemimpinan OSIS.' },
    { name: 'Nadia Larasati, M.Sn.', field: 'Bahasa & Seni', role: 'Guru Seni Musik & Desain', bio: 'Konduktor Nusantara Choir dan pengarah festival seni tahunan.' },
    { name: 'Fajar Hidayat, S.Pd., M.Hum.', field: 'Bahasa & Seni', role: 'Guru Bahasa Jepang & Sastra', bio: 'Penguji persiapan JLPT dan program pertukaran pelajar Jepang.' }
  ];

  let NEWS = [
    {
      id: 'news-1',
      title: 'Tim Robotika Nusantara Cendekia Raih Juara 1 di Singapura',
      category: 'Prestasi',
      date: '18 Desember 2026',
      image: 'assets/facility-lab.jpg',
      excerpt: 'Karya robot pemilah limbah otomatis berbasis kecerdasan buatan mengungguli 42 tim pelajar se-Asia Tenggara.',
      content: [
        'Tim Robotika SMA Nusantara Cendekia kembali mengharumkan nama Indonesia dengan meraih Juara 1 pada ajang ASEAN Youth Robotics Challenge 2026 di Singapura.',
        'Robot yang dinamakan EcoSort-V2 mampu mengenali dan memilah lima jenis limbah rumah tangga secara otomatis menggunakan kamera berdaya rendah dan algoritma klasifikasi ringan.',
        'Para siswa mengerjakan prototipe ini selama empat bulan di Laboratorium Sains & Robotika dengan bimbingan guru Informatika dan alumni teknik elektro.'
      ]
    },
    {
      id: 'news-2',
      title: 'Peresmian Perpustakaan Digital & Ruang Literasi Dua Lantai',
      category: 'Kampus',
      date: '09 Desember 2026',
      image: 'assets/facility-library.jpg',
      excerpt: 'Fasilitas baru ini menghadirkan 18.000 koleksi buku, bilik riset hening, dan akses jurnal ilmiah daring.',
      content: [
        'Sebagai komitmen membangun budaya baca dan riset mandiri, SMA Nusantara Cendekia resmi membuka gedung Perpustakaan Digital dua lantai dengan desain kaca menghadap taman tropis.',
        'Dilengkapi sistem katalog pintar berbasis web, ruang diskusi kedap suara, serta layanan akses e-library yang terhubung dengan kartu pelajar.',
        'Perpustakaan beroperasi setiap Senin hingga Sabtu pukul 07.00 – 17.00 WIB untuk seluruh siswa, guru, dan tamu kunjungan akademik.'
      ]
    },
    {
      id: 'news-3',
      title: 'Malam Apresiasi Seni & Konser Amal Tahunan 2026',
      category: 'Kegiatan',
      date: '28 November 2026',
      image: 'assets/facility-auditorium.jpg',
      excerpt: 'Ratusan siswa menampilkan orkestra, tari daerah, dan teater musikal di Auditorium utama kampus.',
      content: [
        'Auditorium Nusantara dipenuhi lebih dari 600 orang tua, alumni, dan tamu undangan dalam gelaran Malam Apresiasi Seni tahunan bertajuk “Harmoni Nusantara”.',
        'Seluruh donasi tiket disalurkan untuk program beasiswa literasi dan pengadaan buku di tiga sekolah mitra daerah tertinggal.',
        'Acara ini menjadi puncak kolaborasi antara klub paduan suara, orkestra kamar, desain panggung, dan produksi multimedia.'
      ]
    },
    {
      id: 'news-4',
      title: 'Pendaftaran PPDB Gelombang I & Jalur Prestasi Resmi Dibuka',
      category: 'Pengumuman',
      date: '15 November 2026',
      image: 'assets/hero-campus.jpg',
      excerpt: 'Calon peserta didik dapat mendaftar daring melalui halaman PPDB dan memperoleh bukti registrasi seketika.',
      content: [
        'SMA Nusantara Cendekia membuka penerimaan peserta didik baru Tahun Ajaran 2026/2027 untuk jalur Reguler Akademik, Jalur Prestasi, dan Beasiswa Nusantara.',
        'Pendaftaran dilaksanakan secara daring melalui formulir resmi di situs ini mulai 1 hingga 31 Januari 2027 tanpa biaya konsultasi awal.',
        'Orang tua dan calon siswa dipersilakan menjadwalkan tur kampus setiap hari Selasa, Kamis, atau Sabtu melalui halaman Kontak.'
      ]
    }
  ];

  let AGENDA = [
    { day: '05', month: 'Jan', title: 'Open House & Tur Kampus', place: 'Auditorium Utama • 09.00 WIB' },
    { day: '18', month: 'Jan', title: 'Webinar Beasiswa & Kampus Global', place: 'Daring (Zoom) • 10.00 WIB' },
    { day: '31', month: 'Jan', title: 'Batas Akhir PPDB Gelombang I', place: 'Portal PPDB • 23.59 WIB' },
    { day: '06', month: 'Feb', title: 'Asesmen Diagnostik & Wawancara', place: 'Gedung Akademik • 08.00 WIB' },
    { day: '15', month: 'Feb', title: 'Pengumuman Seleksi Gelombang I', place: 'Portal Akademik • 13.00 WIB' }
  ];

  let GALLERY = [
    { image: 'assets/hero-campus.jpg', caption: 'Gedung Utama & Atrium Kaca SMA Nusantara Cendekia', wide: true },
    { image: 'assets/facility-lab.jpg', caption: 'Kolaborasi Riset di Laboratorium Sains & Robotika' },
    { image: 'assets/facility-library.jpg', caption: 'Suasana Belajar Tenang di Perpustakaan Digital' },
    { image: 'assets/facility-auditorium.jpg', caption: 'Auditorium Utama & Gedung Pertunjukan Seni' },
    { image: 'assets/facility-sports.jpg', caption: 'Gelanggang Olahraga Indoor & Lintasan Atletik' },
    { image: 'assets/principal.jpg', caption: 'Kepemimpinan Akademik & Budaya Literasi Sekolah', wide: true }
  ];

  let SCHEDULES = {
    'X-STEM-1': [
      ['Senin', '07.30 – 09.00', 'Matematika Wajib', 'R. 201'],
      ['Selasa', '09.15 – 10.45', 'Fisika & Praktikum', 'Lab Fisika'],
      ['Rabu', '07.30 – 09.00', 'Informatika & Algoritma', 'Lab Komp. 1'],
      ['Kamis', '10.45 – 12.15', 'Kimia Dasar', 'Lab Kimia'],
      ['Jumat', '08.00 – 09.30', 'Bahasa Inggris Akademik', 'R. 201']
    ],
    'XI-EKO-2': [
      ['Senin', '07.30 – 09.00', 'Ekonomi Makro', 'R. 304'],
      ['Selasa', '09.15 – 10.45', 'Akuntansi Perusahaan', 'R. 304'],
      ['Rabu', '10.45 – 12.15', 'Sosiologi & Kebijakan', 'R. 306'],
      ['Kamis', '07.30 – 09.00', 'Matematika Keuangan', 'R. 304'],
      ['Jumat', '08.00 – 09.30', 'Inkubator Bisnis & Debat', 'Auditorium']
    ],
    'XII-BGS-1': [
      ['Senin', '07.30 – 09.00', 'Academic Writing & IELTS', 'R. 402'],
      ['Selasa', '09.15 – 10.45', 'Global History & Diplomacy', 'R. 402'],
      ['Rabu', '07.30 – 09.00', 'Calculus / Statistics', 'R. 401'],
      ['Kamis', '10.45 – 12.15', 'Bahasa Asing Pilihan', 'Studio Bahasa'],
      ['Jumat', '08.00 – 09.30', 'Scholarship Essay Clinic', 'Perpustakaan']
    ]
  };

  let ACADEMIC_CALENDAR = [
    ['Awal Semester Genap TP 2026/2027', '4 Januari 2027'],
    ['Open House & Campus Tour Calon Siswa', '5 Januari 2027'],
    ['Penilaian Tengah Semester (PTS)', '8 – 13 Maret 2027'],
    ['Pekan Riset & Festival Karya Siswa', '19 – 23 April 2027'],
    ['Penilaian Akhir Tahun (PAT)', '7 – 15 Juni 2027'],
    ['Wisuda & Pelepasan Angkatan XXXVI', '26 Juni 2027']
  ];

  const DEFAULT_PPDB_RECORD = {
    regNo: 'NC-2027-001',
    name: 'Nadia Putri Maharani',
    nisn: '0081234567',
    school: 'SMP Negeri 5 Jakarta',
    track: 'Prestasi Akademik / Non-Akademik',
    program: 'Bilingual Global Scholars',
    parent: 'Budi Maharani',
    phone: '081234567890',
    email: 'nadia.putri@contoh.sch.id',
    status: 'Terverifikasi — Terjadwal Asesmen 6 Feb 2027',
    createdAt: '2026-12-20T08:30:00Z'
  };

  /* ---------- Render Functions ---------- */
  function renderFacilities(filter = 'all') {
    const grid = $('#facilities-grid');
    const items = filter === 'all' ? FACILITIES : FACILITIES.filter((f) => f.category === filter);
    grid.innerHTML = items.map((item) => `
      <article class="facility-card">
        <div class="facility-card__media">
          <img src="${escapeHtml(item.image)}" alt="${escapeHtml(item.title)}" loading="lazy" />
          <span class="facility-card__cat">${escapeHtml(item.label)}</span>
        </div>
        <div class="facility-card__body">
          <h3>${escapeHtml(item.title)}</h3>
          <p>${escapeHtml(item.desc)}</p>
        </div>
      </article>
    `).join('');
  }

  function renderAchievements(filter = 'all') {
    const grid = $('#achievements-grid');
    const items = filter === 'all' ? ACHIEVEMENTS : ACHIEVEMENTS.filter((a) => a.category === filter);
    grid.innerHTML = items.map((item) => `
      <article class="achievement-card">
        <div class="achievement-card__top">
          <span class="achievement-card__medal">${escapeHtml(item.medal)}</span>
          <span class="achievement-card__year">${escapeHtml(item.year)}</span>
        </div>
        <h3>${escapeHtml(item.title)}</h3>
        <p>${escapeHtml(item.desc)}</p>
        <div class="achievement-card__winner">${escapeHtml(item.winner)}</div>
      </article>
    `).join('');
  }

  function getInitials(name) {
    const clean = name.replace(/(Drs?\.|Ir\.|H\.|M\.\w+\.?|S\.\w+\.?)/g, '').trim();
    const parts = clean.split(/\s+/).filter(Boolean);
    return ((parts[0]?.[0] || '') + (parts[1]?.[0] || '')).toUpperCase() || 'NC';
  }

  function renderTeachers(filter = 'all') {
    const grid = $('#teachers-grid');
    const items = filter === 'all' ? TEACHERS : TEACHERS.filter((t) => t.field === filter);
    grid.innerHTML = items.map((t) => {
      const initials = escapeHtml(getInitials(t.name));
      const avatarContent = t.photo_url
        ? `<img src="${escapeHtml(t.photo_url)}" alt="${escapeHtml(t.name)}" loading="lazy" data-fallback-initials="${initials}" />`
        : initials;
      return `
      <article class="teacher-card">
        <div class="teacher-card__avatar" ${t.photo_url ? '' : 'aria-hidden="true"'}>${avatarContent}</div>
        <h3>${escapeHtml(t.name)}</h3>
        <span class="teacher-card__role">${escapeHtml(t.role)}</span>
        <p>${escapeHtml(t.bio)}</p>
      </article>
      `;
    }).join('');

    // Fallback to initials if an image URL fails to load
    $$('#teachers-grid img[data-fallback-initials]').forEach((img) => {
      img.addEventListener('error', () => {
        const parent = img.parentElement;
        if (parent) parent.textContent = img.dataset.fallbackInitials || 'NC';
      }, { once: true });
    });
  }

  function renderNewsAndAgenda() {
    $('#news-grid').innerHTML = NEWS.map((n) => `
      <article class="news-card">
        <div class="news-card__media">
          <img src="${escapeHtml(n.image)}" alt="${escapeHtml(n.title)}" loading="lazy" />
        </div>
        <div class="news-card__body">
          <div class="news-card__meta">
            <span class="news-card__cat">${escapeHtml(n.category)}</span>
            <span aria-hidden="true">•</span>
            <span>${escapeHtml(n.date)}</span>
          </div>
          <h3>${escapeHtml(n.title)}</h3>
          <p>${escapeHtml(n.excerpt)}</p>
          <button type="button" class="text-link link-like" data-read-article="${escapeHtml(n.id)}">
            Baca Selengkapnya <span aria-hidden="true">→</span>
          </button>
        </div>
      </article>
    `).join('');

    $('#agenda-list').innerHTML = AGENDA.map((a) => `
      <li class="agenda-item">
        <div class="agenda-item__date">
          <strong>${escapeHtml(a.day)}</strong>
          <span>${escapeHtml(a.month)}</span>
        </div>
        <div>
          <strong class="agenda-item__title">${escapeHtml(a.title)}</strong>
          <small>${escapeHtml(a.place)}</small>
        </div>
      </li>
    `).join('');
  }

  function renderGallery() {
    $('#gallery-grid').innerHTML = GALLERY.map((g, idx) => `
      <button type="button" class="gallery-item ${g.wide ? 'gallery-item--wide' : ''}"
        data-gallery-index="${idx}" data-caption="${escapeHtml(g.caption)}"
        aria-label="Lihat foto: ${escapeHtml(g.caption)}">
        <img src="${escapeHtml(g.image)}" alt="${escapeHtml(g.caption)}" loading="lazy" />
      </button>
    `).join('');
  }

  function renderSchedule(classKey) {
    const rows = SCHEDULES[classKey] || [];
    $('#schedule-table-wrap').innerHTML = `
      <table class="data-table">
        <thead>
          <tr><th>Hari</th><th>Waktu</th><th>Mata Pelajaran</th><th>Ruang</th></tr>
        </thead>
        <tbody>
          ${rows.map((r) => `<tr>${r.map((c) => `<td>${escapeHtml(c)}</td>`).join('')}</tr>`).join('')}
        </tbody>
      </table>
    `;
  }

  function renderCalendar() {
    $('#portal-kalender').innerHTML = `
      <div class="calendar-list">
        ${ACADEMIC_CALENDAR.map(([label, date]) => `
          <div class="calendar-row">
            <strong>${escapeHtml(label)}</strong>
            <span>${escapeHtml(date)}</span>
          </div>
        `).join('')}
      </div>
    `;
  }

  /* ---------- Modal Helpers ---------- */
  let lastFocused = null;
  let activeLightboxIndex = 0;

  function openModal(modalEl) {
    if (!modalEl) return;
    lastFocused = document.activeElement;
    modalEl.hidden = false;
    document.body.style.overflow = 'hidden';
  }

  function closeModal(modalEl) {
    if (!modalEl) return;
    modalEl.hidden = true;
    const anyOpen = $$('.modal').some((m) => !m.hidden);
    if (!anyOpen) document.body.style.overflow = '';
    if (lastFocused && typeof lastFocused.focus === 'function') {
      lastFocused.focus();
    }
  }

  function openArticle(articleId) {
    const item = NEWS.find((n) => n.id === articleId);
    if (!item) return;
    $('#article-modal-body').innerHTML = `
      <span class="article-meta">${escapeHtml(item.category)} • ${escapeHtml(item.date)}</span>
      <h3 id="article-modal-title">${escapeHtml(item.title)}</h3>
      <img src="${escapeHtml(item.image)}" alt="${escapeHtml(item.title)}" class="article-cover" />
      ${item.content.map((p) => `<p>${escapeHtml(p)}</p>`).join('')}
    `;
    openModal($('#article-modal'));
  }

  function updateLightbox(index) {
    activeLightboxIndex = (index + GALLERY.length) % GALLERY.length;
    const item = GALLERY[activeLightboxIndex];
    $('#lightbox-img').src = item.image;
    $('#lightbox-img').alt = item.caption;
    $('#lightbox-caption').textContent = `${item.caption} (${activeLightboxIndex + 1}/${GALLERY.length})`;
  }

  function switchPortalTab(tabName) {
    $$('.portal-tab').forEach((btn) => {
      btn.classList.toggle('is-active', btn.dataset.tabTarget === tabName);
    });
    $$('.portal-pane').forEach((pane) => {
      pane.classList.toggle('is-active', pane.dataset.pane === tabName);
    });
  }

  /* ---------- PPDB Storage & Validation ---------- */
  function loadPpdbRecords() {
    try {
      const raw = window.localStorage.getItem(STORAGE_KEY);
      const parsed = raw ? JSON.parse(raw) : [];
      const list = Array.isArray(parsed) ? parsed : [];
      if (!list.some((r) => r.regNo === DEFAULT_PPDB_RECORD.regNo)) {
        list.unshift(DEFAULT_PPDB_RECORD);
      }
      return list;
    } catch {
      return [DEFAULT_PPDB_RECORD];
    }
  }

  function savePpdbRecord(record) {
    const records = loadPpdbRecords().filter((r) => r.regNo !== record.regNo);
    records.unshift(record);
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(records));
    } catch {
      // Ignore quota errors in private browsing
    }
  }

  function setFieldError(input, message) {
    const wrap = input.closest('.form-field');
    if (!wrap) return;
    wrap.classList.toggle('has-error', Boolean(message));
    const small = wrap.querySelector('.form-error');
    if (small) small.textContent = message || '';
  }

  function renderReceipt(record) {
    const created = new Date(record.createdAt).toLocaleString('id-ID', {
      dateStyle: 'long',
      timeStyle: 'short'
    });
    $('#receipt-body').innerHTML = `
      <div class="receipt">
        <div class="receipt__head">
          <img src="assets/crest.svg" alt="" width="44" height="44" />
          <div>
            <h3 id="receipt-title">Bukti Pendaftaran PPDB 2026/2027</h3>
            <span>${escapeHtml(currentSettings.school_name)} • NPSN ${escapeHtml(currentSettings.npsn)}</span>
          </div>
        </div>
        <div class="receipt__code">
          <span>Nomor Registrasi</span>
          <strong>${escapeHtml(record.regNo)}</strong>
        </div>
        <table class="receipt__table">
          <tr><td>Nama Lengkap</td><td>${escapeHtml(record.name)}</td></tr>
          <tr><td>NISN</td><td>${escapeHtml(record.nisn)}</td></tr>
          <tr><td>Asal Sekolah</td><td>${escapeHtml(record.school)}</td></tr>
          <tr><td>Jalur Pendaftaran</td><td>${escapeHtml(record.track)}</td></tr>
          <tr><td>Peminatan Utama</td><td>${escapeHtml(record.program)}</td></tr>
          <tr><td>Nama Orang Tua/Wali</td><td>${escapeHtml(record.parent)}</td></tr>
          <tr><td>No. WhatsApp / Email</td><td>${escapeHtml(record.phone)} / ${escapeHtml(record.email)}</td></tr>
          <tr><td>Status</td><td>${escapeHtml(record.status)}</td></tr>
          <tr><td>Waktu Pendaftaran</td><td>${escapeHtml(created)}</td></tr>
        </table>
      </div>
    `;
    openModal($('#receipt-modal'));
  }

  /* ---------- Counters & Scroll Reveal ---------- */
  function animateCounter(el) {
    const target = Number(el.dataset.count || 0);
    const suffix = el.dataset.suffix || '';
    const duration = 1200;
    const start = performance.now();

    function step(now) {
      const progress = Math.min((now - start) / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      const value = Math.round(target * eased);
      el.textContent = value.toLocaleString('id-ID') + suffix;
      if (progress < 1) requestAnimationFrame(step);
    }
    requestAnimationFrame(step);
  }

  function initObservers() {
    const reveals = $$('.reveal');
    if ('IntersectionObserver' in window) {
      const io = new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            io.unobserve(entry.target);
          }
        });
      }, { threshold: 0.12 });
      reveals.forEach((el) => io.observe(el));

      const statsEl = $('.hero__stats');
      if (statsEl) {
        const statsIo = new IntersectionObserver((entries) => {
          if (entries[0].isIntersecting) {
            $$('.stat__value[data-count]').forEach(animateCounter);
            statsIo.disconnect();
          }
        }, { threshold: 0.35 });
        statsIo.observe(statsEl);
      }
    } else {
      reveals.forEach((el) => el.classList.add('is-visible'));
    }
  }

  /* ---------- Bind Events ---------- */
  function bindEvents() {
    // Sticky header state
    const header = $('#site-header');
    window.addEventListener('scroll', () => {
      header.classList.toggle('is-scrolled', window.scrollY > 36);
    }, { passive: true });

    // Mobile drawer
    const drawer = $('#mobile-drawer');
    const backdrop = $('#drawer-backdrop');
    const toggleBtn = $('#nav-toggle');
    const closeDrawer = () => {
      drawer.classList.remove('is-open');
      drawer.setAttribute('aria-hidden', 'true');
      backdrop.hidden = true;
      toggleBtn.setAttribute('aria-expanded', 'false');
    };
    toggleBtn.addEventListener('click', () => {
      drawer.classList.add('is-open');
      drawer.setAttribute('aria-hidden', 'false');
      backdrop.hidden = false;
      toggleBtn.setAttribute('aria-expanded', 'true');
    });
    $('#drawer-close').addEventListener('click', closeDrawer);
    backdrop.addEventListener('click', closeDrawer);
    $$('.mobile-drawer__nav a').forEach((link) => link.addEventListener('click', closeDrawer));

    // Filter bars
    function setupFilter(attr, renderer) {
      $$(`[${attr}]`).forEach((btn) => {
        btn.addEventListener('click', () => {
          const bar = btn.parentElement;
          $$('.filter-btn', bar).forEach((b) => {
            b.classList.remove('is-active');
            b.setAttribute('aria-selected', 'false');
          });
          btn.classList.add('is-active');
          btn.setAttribute('aria-selected', 'true');
          renderer(btn.getAttribute(attr));
        });
      });
    }
    setupFilter('data-facility-filter', renderFacilities);
    setupFilter('data-achievement-filter', renderAchievements);
    setupFilter('data-teacher-filter', renderTeachers);

    // Article reader delegation
    $('#news-grid').addEventListener('click', (e) => {
      const btn = e.target.closest('[data-read-article]');
      if (btn) openArticle(btn.dataset.readArticle);
    });

    // Gallery lightbox delegation
    $('#gallery-grid').addEventListener('click', (e) => {
      const btn = e.target.closest('[data-gallery-index]');
      if (!btn) return;
      updateLightbox(Number(btn.dataset.galleryIndex));
      openModal($('#lightbox-modal'));
    });
    $('#lightbox-prev').addEventListener('click', () => updateLightbox(activeLightboxIndex - 1));
    $('#lightbox-next').addEventListener('click', () => updateLightbox(activeLightboxIndex + 1));

    // Open portal triggers
    document.addEventListener('click', (e) => {
      const portalBtn = e.target.closest('[data-open-portal]');
      if (portalBtn) {
        closeDrawer();
        const tab = portalBtn.dataset.portalTab || 'jadwal';
        switchPortalTab(tab);
        openModal($('#portal-modal'));
      }
      if (e.target.closest('[data-close-modal]')) {
        const modal = e.target.closest('.modal');
        closeModal(modal);
      }
    });

    // Portal tabs & class selector
    $$('.portal-tab').forEach((tab) => {
      tab.addEventListener('click', () => switchPortalTab(tab.dataset.tabTarget));
    });
    $('#class-select').addEventListener('change', (e) => renderSchedule(e.target.value));

    // Keyboard shortcuts
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        closeDrawer();
        $$('.modal').forEach((m) => { if (!m.hidden) closeModal(m); });
      }
      if (!$('#lightbox-modal').hidden) {
        if (e.key === 'ArrowLeft') updateLightbox(activeLightboxIndex - 1);
        if (e.key === 'ArrowRight') updateLightbox(activeLightboxIndex + 1);
      }
    });

    // Print receipt
    $('#print-receipt-btn').addEventListener('click', () => window.print());

    // PPDB form validation & submit
    $('#ppdb-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const form = e.currentTarget;
      const fields = {
        name: $('#ppdb-name'),
        nisn: $('#ppdb-nisn'),
        school: $('#ppdb-school'),
        track: $('#ppdb-track'),
        program: $('#ppdb-program'),
        parent: $('#ppdb-parent'),
        phone: $('#ppdb-phone'),
        email: $('#ppdb-email')
      };
      let valid = true;

      if (fields.name.value.trim().length < 3) { setFieldError(fields.name, 'Masukkan nama lengkap minimal 3 karakter.'); valid = false; } else setFieldError(fields.name, '');
      if (!/^\d{10}$/.test(fields.nisn.value.trim())) { setFieldError(fields.nisn, 'NISN harus terdiri dari 10 digit angka.'); valid = false; } else setFieldError(fields.nisn, '');
      if (fields.school.value.trim().length < 3) { setFieldError(fields.school, 'Asal sekolah wajib diisi.'); valid = false; } else setFieldError(fields.school, '');
      if (!fields.track.value) { setFieldError(fields.track, 'Pilih jalur pendaftaran.'); valid = false; } else setFieldError(fields.track, '');
      if (!fields.program.value) { setFieldError(fields.program, 'Pilih peminatan utama.'); valid = false; } else setFieldError(fields.program, '');
      if (fields.parent.value.trim().length < 3) { setFieldError(fields.parent, 'Nama orang tua/wali wajib diisi.'); valid = false; } else setFieldError(fields.parent, '');
      if (!/^(\+62|0)\d{8,13}$/.test(fields.phone.value.replace(/[\s-]/g, ''))) { setFieldError(fields.phone, 'Nomor WhatsApp tidak valid.'); valid = false; } else setFieldError(fields.phone, '');
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(fields.email.value.trim())) { setFieldError(fields.email, 'Format email tidak valid.'); valid = false; } else setFieldError(fields.email, '');

      if (!$('#ppdb-agree').checked) {
        showToast('Mohon centang pernyataan kebenaran data terlebih dahulu.');
        valid = false;
      }
      if (!valid) return;

      if (apiAvailable) {
        const fd = new FormData(form);
        fd.append('csrf_token', csrfToken);
        const submitBtn = form.querySelector('button[type="submit"]');
        if (submitBtn) submitBtn.disabled = true;
        try {
          const res = await fetch('api/ppdb.php', { method: 'POST', body: fd });
          const payload = await res.json();
          if (!res.ok || !payload.ok) {
            showToast(payload.message || 'Gagal menyimpan pendaftaran.');
            return;
          }
          form.reset();
          showToast(`Pendaftaran tersimpan! Nomor registrasi: ${payload.data.regNo}`);
          renderReceipt(payload.data);
        } catch {
          showToast('Tidak dapat terhubung ke server PPDB.');
        } finally {
          if (submitBtn) submitBtn.disabled = false;
        }
        return;
      }

      const records = loadPpdbRecords();
      const nextNum = String(records.length + 1).padStart(3, '0');
      const record = {
        regNo: `NC-2027-${nextNum}`,
        name: fields.name.value.trim(),
        nisn: fields.nisn.value.trim(),
        school: fields.school.value.trim(),
        track: fields.track.value,
        program: fields.program.value,
        parent: fields.parent.value.trim(),
        phone: fields.phone.value.trim(),
        email: fields.email.value.trim(),
        notes: $('#ppdb-notes').value.trim(),
        status: 'Diterima — Menunggu Verifikasi Berkas (Simulasi Lokal)',
        createdAt: new Date().toISOString()
      };
      savePpdbRecord(record);
      form.reset();
      showToast(`Pendaftaran berhasil! Nomor registrasi: ${record.regNo}`);
      renderReceipt(record);
    });

    // PPDB lookup
    $('#ppdb-lookup-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const query = $('#ppdb-lookup-input').value.trim();
      const out = $('#ppdb-lookup-result');
      if (!query) return;

      if (apiAvailable) {
        try {
          const res = await fetch(`api/public.php?action=ppdb_status&q=${encodeURIComponent(query)}`);
          const payload = await res.json();
          if (res.ok && payload.ok && payload.data) {
            const d = payload.data;
            out.innerHTML = `
              <div class="status-card status-card--ok">
                <strong>${escapeHtml(d.reg_no)} — ${escapeHtml(d.full_name)}</strong><br />
                <span>Peminatan: ${escapeHtml(d.program_name)} (${escapeHtml(d.admission_track)})</span><br />
                <span>Status: <strong>${escapeHtml(d.status_label)}</strong></span>
                ${d.status_note ? `<br /><small>${escapeHtml(d.status_note)}</small>` : ''}
              </div>
            `;
          } else {
            out.innerHTML = `<div class="status-card status-card--miss">${escapeHtml(payload.message || 'Data tidak ditemukan.')}</div>`;
          }
          return;
        } catch {
          // fallback to local check below
        }
      }

      const upper = query.toUpperCase();
      const records = loadPpdbRecords();
      const found = records.find((r) => r.regNo.toUpperCase() === upper || r.nisn === query);
      if (found) {
        out.innerHTML = `
          <div class="status-card status-card--ok">
            <strong>${escapeHtml(found.regNo)} — ${escapeHtml(found.name)}</strong><br />
            <span>Peminatan: ${escapeHtml(found.program)} (${escapeHtml(found.track)})</span><br />
            <span>Status: <strong>${escapeHtml(found.status)}</strong></span>
          </div>
        `;
      } else {
        out.innerHTML = `
          <div class="status-card status-card--miss">
            Data dengan nomor registrasi atau NISN <strong>${escapeHtml(query)}</strong> tidak ditemukan.
          </div>
        `;
      }
    });

    // Contact form
    $('#contact-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const form = e.currentTarget;
      const name = $('#contact-name').value.trim();
      const email = $('#contact-email').value.trim();
      const topic = $('#contact-topic').value;
      const message = $('#contact-message').value.trim();
      if (!name || !email || !message) {
        showToast('Mohon lengkapi nama, email, dan pesan Anda.');
        return;
      }
      if (apiAvailable) {
        try {
          const res = await fetch('api/contact.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-Token': csrfToken },
            body: JSON.stringify({ type: 'contact', name, email, topic, message, csrf_token: csrfToken })
          });
          const payload = await res.json();
          showToast(payload.message || (res.ok ? 'Pesan terkirim.' : 'Gagal mengirim pesan.'));
          if (res.ok && payload.ok) form.reset();
        } catch {
          showToast('Gagal menghubungi server.');
        }
        return;
      }
      form.reset();
      showToast(`Terima kasih, ${name}. Pesan Anda telah diterima oleh tim humas.`);
    });

    // Newsletter form
    $('#newsletter-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const form = e.currentTarget;
      const email = $('#newsletter-email').value.trim();
      if (!email) return;
      if (apiAvailable) {
        try {
          const res = await fetch('api/contact.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-Token': csrfToken },
            body: JSON.stringify({ type: 'newsletter', email, csrf_token: csrfToken })
          });
          const payload = await res.json();
          showToast(payload.message || 'Berhasil berlangganan buletin.');
          if (res.ok && payload.ok) form.reset();
        } catch {
          showToast('Gagal menghubungi server.');
        }
        return;
      }
      form.reset();
      showToast('Anda berhasil berlangganan buletin bulanan sekolah.');
    });
  }

  /* ---------- Apply School Settings from API to DOM ---------- */
  function applySettings(s) {
    if (!s || typeof s !== 'object') return;
    currentSettings = { ...currentSettings, ...s };

    const schoolName = s.school_name || 'SMA Nusantara Cendekia';
    const tagline = s.tagline || '';
    const npsn = s.npsn || '20108842';
    const accreditation = s.accreditation || 'A (Unggul)';
    const phone = s.phone || '';
    const email = s.email || '';
    const address = s.address || '';
    const officeHours = s.office_hours || '';

    document.title = tagline ? `${schoolName} — ${tagline}` : schoolName;

    // Topbar info
    const topInfoSpans = $$('.topbar__info span:not(.topbar__dot)');
    if (topInfoSpans[1]) topInfoSpans[1].textContent = `Akreditasi ${accreditation}`;
    if (topInfoSpans[2]) topInfoSpans[2].textContent = `NPSN: ${npsn}`;

    // Topbar phone & email
    const topPhone = $('.topbar__actions a[href^="tel:"]');
    if (topPhone && phone) {
      topPhone.href = `tel:${phone.replace(/[^\d+]/g, '')}`;
      const svg = topPhone.querySelector('svg');
      topPhone.textContent = '';
      if (svg) topPhone.appendChild(svg);
      topPhone.appendChild(document.createTextNode(' ' + phone));
    }
    const topEmail = $('.topbar__actions a[href^="mailto:"]');
    if (topEmail && email) {
      topEmail.href = `mailto:${email}`;
      const svg = topEmail.querySelector('svg');
      topEmail.textContent = '';
      if (svg) topEmail.appendChild(svg);
      topEmail.appendChild(document.createTextNode(' ' + email));
    }

    // Brand names (header, mobile drawer, footer)
    const headerBrand = $('#site-header .brand');
    if (headerBrand) headerBrand.setAttribute('aria-label', `Beranda ${schoolName}`);
    $$('.brand__name').forEach((el) => { el.textContent = schoolName; });
    const headerSub = $('#site-header .brand__sub');
    if (headerSub && tagline) headerSub.textContent = tagline;
    const footerSub = $('.site-footer .brand__sub');
    if (footerSub) footerSub.textContent = `Akreditasi ${accreditation} • NPSN ${npsn}`;

    // Principal & profile
    if (s.established_year) {
      const estEl = $('.principal-card__eyebrow');
      if (estEl) estEl.textContent = `Didirikan Sejak ${s.established_year}`;
      const yearsStrong = $('.about__meta div:first-child strong');
      const age = Math.max(1, new Date().getFullYear() - Number(s.established_year));
      if (yearsStrong) yearsStrong.textContent = `${age} Tahun`;
    }
    if (s.principal_name) {
      const pName = $('.principal-card strong');
      if (pName) pName.textContent = s.principal_name;
      const pImg = $('.portrait-frame img');
      if (pImg) pImg.alt = `${s.principal_name}, Kepala ${schoolName}`;
    }
    if (s.principal_photo) {
      const pImg = $('.portrait-frame img');
      if (pImg) pImg.src = s.principal_photo;
    }
    if (s.principal_quote) {
      const qEl = $('.quote');
      if (qEl) qEl.textContent = `“${s.principal_quote.replace(/^[“"]+|[”"]+$/g, '')}”`;
    }
    if (s.vision) {
      const vEl = $('.vision-card:first-child p');
      if (vEl) vEl.textContent = s.vision;
    }
    if (Array.isArray(s.missions) && s.missions.length) {
      const mList = $('.vision-card:last-child ul');
      if (mList) {
        mList.innerHTML = s.missions.map((m) => `<li>${escapeHtml(m)}</li>`).join('');
      }
    }

    // Meta & stats
    if (s.teacher_student_ratio) {
      const ratioStrong = $('.about__meta div:nth-child(2) strong');
      if (ratioStrong) ratioStrong.textContent = s.teacher_student_ratio.replace(':', ' : ');
    }
    if (s.extracurricular_count !== undefined && s.extracurricular_count !== null) {
      const exStrong = $('.about__meta div:nth-child(3) strong');
      if (exStrong) exStrong.textContent = `${s.extracurricular_count} Klub`;
    }
    if (s.graduation_rate_pct !== undefined && s.graduation_rate_pct !== null) {
      const gradEl = $('.hero__stats .stat:nth-child(2) .stat__value');
      if (gradEl) {
        gradEl.dataset.count = String(s.graduation_rate_pct);
        gradEl.textContent = `${s.graduation_rate_pct}%`;
      }
    }

    // Profile lead text mentions school name & ratio
    const profileLead = $('.about__body .section-lead');
    if (profileLead && s.teacher_student_ratio) {
      profileLead.textContent = `Selama lebih dari tiga dekade, ${schoolName} konsisten menghadirkan ruang belajar yang hangat, disiplin, dan adaptif terhadap perkembangan zaman. Dengan rasio guru-siswa ${s.teacher_student_ratio}, setiap peserta didik mendapatkan perhatian personal untuk mengembangkan potensi akademik maupun bakat non-akademiknya.`;
    }

    // Contact section
    const contactPs = $$('.contact-items .contact-item p');
    if (contactPs[0] && address) contactPs[0].textContent = address;
    if (contactPs[1] && officeHours) contactPs[1].textContent = officeHours;
    if (contactPs[2] && (phone || email)) contactPs[2].textContent = `${phone}  |  ${email}`;

    // PPDB heading & Footer bottom
    const ppdbTitle = $('.ppdb-info .section-title');
    if (ppdbTitle) ppdbTitle.textContent = `Bergabung Menjadi Bagian dari Keluarga ${schoolName}`;
    const footerBottom = $$('.footer__bottom span');
    if (footerBottom[0]) footerBottom[0].textContent = `© ${new Date().getFullYear()} ${schoolName}. Seluruh hak cipta dilindungi.`;
    if (footerBottom[1]) footerBottom[1].textContent = `NPSN ${npsn} • Akreditasi ${accreditation} • Kurikulum Merdeka`;
  }

  /* ---------- Hydrate from PHP/MySQL API when available ---------- */
  async function hydrateFromApi() {
    if (window.location.protocol !== 'http:' && window.location.protocol !== 'https:') {
      return;
    }
    try {
      const res = await fetch('api/public.php?action=bootstrap', { cache: 'no-store' });
      if (!res.ok) return;
      const payload = await res.json();
      if (!payload.ok || !payload.data) return;

      apiAvailable = true;
      csrfToken = payload.csrf_token || '';
      const d = payload.data;

      if (d.settings) { applySettings(d.settings); }
      if (Array.isArray(d.facilities) && d.facilities.length) { FACILITIES = d.facilities; renderFacilities('all'); }
      if (Array.isArray(d.achievements) && d.achievements.length) { ACHIEVEMENTS = d.achievements; renderAchievements('all'); }
      if (Array.isArray(d.teachers) && d.teachers.length) { TEACHERS = d.teachers; renderTeachers('all'); }
      if (Array.isArray(d.news) && d.news.length) { NEWS = d.news; }
      if (Array.isArray(d.agendas) && d.agendas.length) { AGENDA = d.agendas; }
      if (Array.isArray(d.news) || Array.isArray(d.agendas)) { renderNewsAndAgenda(); }
      if (Array.isArray(d.gallery) && d.gallery.length) { GALLERY = d.gallery; renderGallery(); }
      if (d.schedules && Object.keys(d.schedules).length) {
        SCHEDULES = d.schedules;
        renderSchedule($('#class-select')?.value || Object.keys(SCHEDULES)[0]);
      }
      if (Array.isArray(d.calendar) && d.calendar.length) { ACADEMIC_CALENDAR = d.calendar; renderCalendar(); }
    } catch {
      // Fallback gracefully to embedded data when API/PHP is not running
    }
  }

  /* ---------- Init ---------- */
  document.addEventListener('DOMContentLoaded', () => {
    renderFacilities('all');
    renderAchievements('all');
    renderTeachers('all');
    renderNewsAndAgenda();
    renderGallery();
    renderSchedule('X-STEM-1');
    renderCalendar();
    initObservers();
    bindEvents();
    hydrateFromApi();
  });
})();
