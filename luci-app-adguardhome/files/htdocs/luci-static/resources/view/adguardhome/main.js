'use strict';
'require view';
'require fs';
'require ui';
'require poll';

var HELPER = '/usr/libexec/adguardhome-luci';

return view.extend({
	load: function() {
		return Promise.all([
			fs.exec(HELPER, ['status']).catch(function() { return { stdout: '' }; }),
			fs.exec(HELPER, ['get-yaml']).catch(function() { return { stdout: '' }; })
		]);
	},

	parseStatus: function(text) {
		var s = {};
		(text || '').split('\n').forEach(function(line) {
			var i = line.indexOf('=');
			if (i > 0) s[line.slice(0, i)] = line.slice(i + 1);
		});
		return s;
	},

	run: function(args, okMsg) {
		return fs.exec(HELPER, args).then(function(res) {
			ui.addNotification(null, E('p', okMsg), 'info');
			return res;
		}).catch(function(err) {
			ui.addNotification(null, E('p', 'Gagal: ' + (err.message || err)), 'danger');
			throw err;
		});
	},

	render: function(data) {
		var self = this;
		var status = this.parseStatus(data[0].stdout);
		var yaml = data[1].stdout || '';

		var statusEl = E('span', { 'style': 'font-weight:bold' });
		var versionEl = E('span');
		var logEl = E('pre', { 'style': 'white-space:pre-wrap;max-height:220px;overflow:auto;display:none' });
		var yamlEl = E('textarea', {
			'style': 'width:100%;height:340px;font-family:monospace',
			'spellcheck': 'false'
		}, yaml);

		var enableBtn, disableBtn;
		function showStatus(s) {
			var penuh = s.running === '1' && s.enabled === '1';
			var mati = s.running !== '1' && s.enabled !== '1';
			statusEl.textContent = s.running === '1' ? '● Berjalan' : '○ Mati';
			statusEl.style.color = s.running === '1' ? '#1a9e4b' : '#c0392b';
			versionEl.textContent = (s.version || '') +
				(s.enabled === '1' ? ' · otomatis menyala saat boot' : ' · tidak otomatis menyala saat boot');
			if (enableBtn) enableBtn.disabled = penuh;
			if (disableBtn) disableBtn.disabled = mati;
		}
		showStatus(status);

		function refresh() {
			return fs.exec(HELPER, ['status']).then(function(res) {
				showStatus(self.parseStatus(res.stdout));
			}).catch(function() {});
		}
		poll.add(refresh, 5);

		enableBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'click': function() { self.run(['enable'], 'AdGuard Home dinyalakan.').then(refresh); }
		}, 'Enable');
		disableBtn = E('button', {
			'class': 'btn cbi-button cbi-button-negative',
			'click': function() { self.run(['disable'], 'AdGuard Home dimatikan.').then(refresh); }
		}, 'Disable');
		showStatus(status);
		var webBtn = E('button', {
			'class': 'btn cbi-button cbi-button-action',
			'click': function() {
				window.open('http://' + window.location.hostname + ':3000', '_blank');
			}
		}, 'Buka Web UI AdGuard Home');
		var updateBtn = E('button', {
			'class': 'btn cbi-button cbi-button-action',
			'click': function() {
				updateBtn.disabled = true;
				logEl.style.display = 'block';
				logEl.textContent = 'Memperbarui paket resmi adguardhome...';
				fs.exec(HELPER, ['update']).then(function(res) {
					logEl.textContent = res.stdout || 'Selesai.';
					ui.addNotification(null, E('p', 'Update core selesai.'), 'info');
				}).catch(function(err) {
					logEl.textContent = 'Gagal: ' + (err.message || err);
				}).finally(function() {
					updateBtn.disabled = false;
					refresh();
				});
			}
		}, 'Update core');
		var saveBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'click': function() {
				saveBtn.disabled = true;
				fs.write('/tmp/adguardhome-yaml-upload', yamlEl.value).then(function() {
					return fs.exec(HELPER, ['set-yaml-file']);
				}).then(function() {
					ui.addNotification(null, E('p', 'YAML tersimpan. Cadangan lama dibuat otomatis.'), 'info');
					refresh();
				}).catch(function(err) {
					ui.addNotification(null, E('p', 'YAML tidak disimpan: ' + (err.message || err)), 'danger');
				}).finally(function() { saveBtn.disabled = false; });
			}
		}, 'Simpan YAML');

		return E('div', { 'class': 'cbi-map' }, [
			E('h2', 'AdGuard Home'),
			E('div', { 'class': 'cbi-section' }, [
				E('p', [statusEl, ' ', versionEl]),
				E('p', [enableBtn, ' ', disableBtn, ' ', webBtn, ' ', updateBtn]),
				logEl
			]),
			E('div', { 'class': 'cbi-section' }, [
				E('h3', 'Konfigurasi YAML'),
				E('p', 'File: ' + (status.config || '/etc/adguardhome.yaml') +
					'. YAML divalidasi AdGuard Home sebelum disimpan; bila rusak, file lama tidak ditimpa.'),
				yamlEl,
				E('p', [saveBtn])
			])
		]);
	},

	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
