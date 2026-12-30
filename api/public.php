<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/functions.php';

$action = $_GET['action'] ?? 'bootstrap';

try {
    $pdo = db();

    if ($action === 'ppdb_status') {
        $q = trim((string) ($_GET['q'] ?? ''));
        if ($q === '') {
            json_response(['ok' => false, 'message' => 'Masukkan nomor registrasi atau NISN.'], 422);
        }

        $stmt = $pdo->prepare(
            'SELECT a.reg_no, a.full_name, a.nisn, a.origin_school, a.admission_track,
                    p.name AS program_name, w.name AS wave_name,
                    a.status, a.status_note, a.submitted_at
             FROM ppdb_applicants a
             INNER JOIN programs p ON p.id = a.program_id
             INNER JOIN ppdb_waves w ON w.id = a.wave_id
             WHERE UPPER(a.reg_no) = UPPER(:reg) OR a.nisn = :nisn
             LIMIT 1'
        );
        $stmt->execute([':reg' => $q, ':nisn' => $q]);
        $row = $stmt->fetch();

        if (!$row) {
            json_response(['ok' => false, 'message' => 'Data pendaftar tidak ditemukan.'], 404);
        }

        $row['status_label'] = ppdb_status_label($row['status']);
        json_response(['ok' => true, 'data' => $row]);
    }

    if ($action === 'bootstrap') {
        $stats = $pdo->query('SELECT * FROM v_school_stats')->fetch() ?: [];
        $settings = $pdo->query(
            'SELECT school_name, tagline, npsn, accreditation, established_year,
                    principal_name, principal_photo, principal_quote, vision, mission_json,
                    phone, email, address, office_hours, graduation_rate_pct,
                    teacher_student_ratio, extracurricular_count
             FROM school_settings WHERE id = 1'
        )->fetch() ?: null;

        if ($settings && isset($settings['mission_json'])) {
            $settings['missions'] = json_decode((string) $settings['mission_json'], true) ?: [];
            unset($settings['mission_json']);
        }

        $programs = $pdo->query(
            'SELECT id, code, slug, tag, name, description, highlights_json, is_featured
             FROM programs WHERE is_active = 1 ORDER BY sort_order ASC, id ASC'
        )->fetchAll();
        foreach ($programs as &$prog) {
            $prog['highlights'] = json_decode((string) ($prog['highlights_json'] ?? '[]'), true) ?: [];
            unset($prog['highlights_json']);
        }
        unset($prog);

        $facilities = $pdo->query(
            'SELECT title, category, label, description AS `desc`, image_url AS image
             FROM facilities WHERE is_active = 1 ORDER BY sort_order ASC, id ASC'
        )->fetchAll();

        $achievements = $pdo->query(
            'SELECT category, medal, year, level, title, description AS `desc`, winner_name AS winner
             FROM achievements ORDER BY year DESC, id DESC LIMIT 12'
        )->fetchAll();

        $teachers = $pdo->query(
            'SELECT full_name AS name, field, role_title AS role, bio, photo_url
             FROM teachers WHERE is_active = 1 ORDER BY sort_order ASC, id ASC'
        )->fetchAll();

        $newsRows = $pdo->query(
            'SELECT id, slug, title, excerpt, content, cover_image_url AS image,
                    category_name AS category, published_at
             FROM v_published_news LIMIT 6'
        )->fetchAll();
        $news = array_map(static function (array $n): array {
            $text = strip_tags((string) $n['content'], '<p><br>');
            $parts = preg_split('#</p>\s*<p>|\n+#i', trim(strip_tags($text))) ?: [];
            $paragraphs = array_values(array_filter(array_map('trim', $parts)));
            return [
                'id'       => 'news-' . $n['id'],
                'title'    => $n['title'],
                'category' => $n['category'],
                'date'     => format_date_id($n['published_at']),
                'image'    => $n['image'],
                'excerpt'  => $n['excerpt'],
                'content'  => $paragraphs ?: [$n['excerpt']],
            ];
        }, $newsRows);

        $agendaRows = $pdo->query(
            'SELECT title, event_date, start_time, location
             FROM agendas WHERE is_public = 1 ORDER BY event_date ASC LIMIT 6'
        )->fetchAll();
        $monthsShort = [1=>'Jan',2=>'Feb',3=>'Mar',4=>'Apr',5=>'Mei',6=>'Jun',7=>'Jul',8=>'Agu',9=>'Sep',10=>'Okt',11=>'Nov',12=>'Des'];
        $agendas = array_map(static function (array $a) use ($monthsShort): array {
            $ts = strtotime($a['event_date']);
            $time = $a['start_time'] ? ' • ' . substr($a['start_time'], 0, 5) . ' WIB' : '';
            return [
                'day'   => $ts ? date('d', $ts) : '01',
                'month' => $ts ? $monthsShort[(int) date('n', $ts)] : '',
                'title' => $a['title'],
                'place' => $a['location'] . $time,
            ];
        }, $agendaRows);

        $gallery = $pdo->query(
            'SELECT image_url AS image, caption, is_wide AS wide
             FROM gallery WHERE is_active = 1 ORDER BY sort_order ASC, id ASC'
        )->fetchAll();
        foreach ($gallery as &$g) {
            $g['wide'] = (bool) $g['wide'];
        }
        unset($g);

        $scheduleRows = $pdo->query('SELECT * FROM v_classroom_schedule')->fetchAll();
        $schedules = [];
        foreach ($scheduleRows as $sr) {
            $schedules[$sr['classroom_code']][] = [
                $sr['day_of_week'],
                $sr['start_label'] . ' – ' . $sr['end_label'],
                $sr['subject_name'],
                $sr['room_label'],
            ];
        }

        $calendarRows = $pdo->query(
            'SELECT title, date_label FROM academic_calendar ORDER BY start_date ASC LIMIT 12'
        )->fetchAll();
        $calendar = array_map(static fn (array $c): array => [$c['title'], $c['date_label']], $calendarRows);

        json_response([
            'ok'         => true,
            'csrf_token' => csrf_token(),
            'data'       => [
                'settings'     => $settings,
                'stats'        => $stats,
                'programs'     => $programs,
                'facilities'   => $facilities,
                'achievements' => $achievements,
                'teachers'     => $teachers,
                'news'         => $news,
                'agendas'      => $agendas,
                'gallery'      => $gallery,
                'schedules'    => $schedules,
                'calendar'     => $calendar,
            ],
        ]);
    }

    json_response(['ok' => false, 'message' => 'Aksi API tidak dikenali.'], 400);
} catch (Throwable $e) {
    error_log('[API_PUBLIC] ' . $e->getMessage());
    json_response(['ok' => false, 'message' => 'Gagal memuat data sekolah dari server.'], 500);
}
