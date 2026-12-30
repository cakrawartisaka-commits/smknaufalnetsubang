    </main>
    <footer class="admin-footer">
      <?= e(APP_NAME) ?> • Panel Administrasi PHP Native &amp; MySQL PDO • v<?= e(APP_VERSION) ?>
    </footer>
  </div>

  <script>
    (function () {
      const btn = document.getElementById('menu-btn');
      const sidebar = document.getElementById('admin-sidebar');
      const backdrop = document.getElementById('sidebar-backdrop');
      if (btn && sidebar && backdrop) {
        const close = () => { sidebar.classList.remove('is-open'); backdrop.hidden = true; };
        btn.addEventListener('click', () => {
          const open = sidebar.classList.toggle('is-open');
          backdrop.hidden = !open;
        });
        backdrop.addEventListener('click', close);
      }
      document.querySelectorAll('[data-confirm]').forEach((el) => {
        el.addEventListener('submit', (e) => {
          if (!window.confirm(el.dataset.confirm || 'Yakin ingin melanjutkan tindakan ini?')) {
            e.preventDefault();
          }
        });
      });
    })();
  </script>
</body>
</html>
