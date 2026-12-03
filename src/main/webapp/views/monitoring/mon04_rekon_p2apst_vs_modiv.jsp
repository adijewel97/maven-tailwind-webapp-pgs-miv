<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<style>
    /* ✅ Paksa semua Header (th) DataTables menjadi Center & Vertikal Tengah */
    #table_monrkp_rekonmodiv th,
    #table_mondaf_rekonmodiv th {
        text-align: center !important;
        vertical-align: middle !important;
    }

    .dataTables_scrollHeadInner th,
    .dataTables_scrollHeadInner table th {
        text-align: center !important;
        vertical-align: middle !important;
    }

    #table_monrkp_rekonmodiv td.text-center,
    #table_mondaf_rekonmodiv td.text-center {
        text-align: center !important;
    }
    
    #table_monrkp_rekonmodiv {
        font-size: 0.75rem;
    }

    /* 🛠️ Perbaikan Utama Lebar Header & Body DataTables agar Sinkron */
    .dataTables_scrollHead table,
    .dataTables_scrollBody table {
        width: 100% !important;
        margin: 0 !important;
    }

    #table_monrkp_rekonmodiv th,
    #table_monrkp_rekonmodiv td {
        font-size: 0.7rem;      
        padding: 4px 8px;      
        white-space: nowrap;    
        overflow: hidden;
        text-overflow: ellipsis;
    }

    #table_monrkp_rekonmodiv th.sorting::after,
    #table_monrkp_rekonmodiv th.sorting_asc::after,
    #table_monrkp_rekonmodiv th.sorting_desc::after {
        display: none !important;
    }

    /* ✅ Pengaturan kontainer scroll agar stabil */
    .dataTables_wrapper {
        width: 100% !important;
        margin: 0 auto;
    }
    
    .dataTables_wrapper .dataTables_scrollHead {
        overflow-x: auto !important;
    }
    
    .dataTables_wrapper .dataTables_scrollBody {
        max-height: 55vh !important;
        overflow-y: auto !important;
        overflow-x: auto !important;
    }

    .dataTables_scrollHead::-webkit-scrollbar {
        display: none;
    }

    /* Header DataTables Detail */
    #table_mondaf_rekonmodiv thead th,
    #table_mondaf_rekonmodiv.dataTable thead th,
    #table_mondaf_rekonmodiv.dataTable thead td {
        font-weight: 700 !important;
        text-align: center !important;
        vertical-align: middle !important;
    }

    #dataModal .modal-body {
        font-size: 0.75rem;
    }

    #dataModal table th,
    #dataModal table td {
        font-size: 0.7rem;
        padding: 4px 6px;
        white-space: nowrap;
    }

    #dataModal table {
        table-layout: auto;
    }

    .modal-xxl {
        max-width: 98% !important;
    }

    #tgl_trans {
        text-transform: uppercase;
        height: 36px !important;
    }

    #tgl_transAndCalendarWrapper {
        height: 38px !important;
    }
</style>

<!-- ✅ Spinner universal -->
<div id="spinnerOverlay"
     class="hidden fixed top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2
            z-[9999] flex-col items-center justify-center bg-white bg-opacity-80
            p-4 rounded-lg shadow-lg pointer-events-none">
    <div class="border-4 border-blue-500 border-t-transparent rounded-full w-8 h-8 animate-spin"></div>
    <span class="text-xs text-gray-600 mt-2 font-medium">Loading...</span>
</div>

<!-- ✅ Global Message Modal -->
<div id="globalMessageModal" class="hidden fixed inset-0 bg-gray-900 bg-opacity-50 justify-center items-center z-50">
    <div class="bg-white rounded-2xl shadow-lg w-96 mx-4">
        <div class="px-6 py-2 border-b">
            <h2 id="globalMessagelabel" class="text-base font-semibold text-gray-700 flex items-center gap-1.5">
                <span id="globalMessageIcon"></span>
                <span id="globalLabelText"></span>
            </h2>
        </div>
        <div class="px-6 py-6">
            <p id="globalMessageText" class="text-gray-600 whitespace-pre-line text-sm">Pesan di sini</p>
        </div>
        <div class="px-6 py-2 text-right border-t flex justify-end gap-2">
            <button id="globalCloseModalBtn"
                class="bg-blue-600 hover:bg-blue-700 text-white text-sm px-3 py-1.5 rounded-lg transition duration-150">
                Close
            </button>
        </div>
    </div>
</div>

<!-- ✅ Modal Input Keterangan Tidak Valid -->
<div id="ketValidasiModal" class="fixed inset-0 bg-black bg-opacity-50 hidden items-center justify-center z-50">
    <div class="bg-white rounded-lg w-full max-w-md mx-4 overflow-hidden flex flex-col shadow-xl">
        <div class="flex justify-between items-center p-4 border-b bg-gray-50">
            <h5 class="text-gray-700 font-bold text-md">Entry Keterangan Tidak Valid</h5>
            <button id="closeKetModalBtn" class="text-gray-500 hover:text-gray-700 text-2xl font-bold">&times;</button>
        </div>
        <div class="p-4 flex flex-col gap-2">
            <label for="inputKetValidasi" class="text-xs text-gray-700 font-medium">Masukkan Keterangan (Maks. 1000 Karakter):</label>
            <textarea id="inputKetValidasi" rows="4" maxlength="1000" class="border border-gray-300 rounded p-2 text-xs focus:outline-none focus:ring-1 focus:ring-blue-500" placeholder="Contoh: DEBET PELUNASAN MANUAL Email rina@gmail.com"></textarea>
        </div>
        <div class="p-4 border-t flex justify-end gap-2 bg-gray-50">
            <button id="batalKetBtn" class="bg-gray-500 hover:bg-gray-600 text-white text-xs px-3 py-2 rounded shadow">Batal</button>
            <button id="prosesSimpanKetBtn" class="bg-blue-600 hover:bg-blue-700 text-white text-xs px-3 py-2 rounded shadow">Simpan</button>
        </div>
    </div>
</div>

<fieldset class="border border-gray-300 rounded p-5 mt-4">
    <legend class="text-sm font-bold px-3">Cek Flag Lunas P2APST Vs MODIV DEBET BANK</legend>

    <div class="mt-1 relative">
        <form id="form-monitoring">
            <div class="grid grid-cols-12 gap-3 mb-2 items-end">
                <!-- Tanggal Transaksi -->
                <div class="col-span-12 md:col-span-3">
                    <label for="tgl_trans" class="block text-gray-700 mb-1 font-medium">Tanggal Transaksi :</label>
                    <div id="tgl_transAndCalendarWrapper" class="flex border border-gray-300 rounded items-center h-[38px] bg-white">
                        <input type="text" id="tgl_trans"
                            class="flex-1 px-3 py-2 text-sm uppercase focus:outline-none focus:ring-1 focus:ring-blue-500"
                            placeholder="Pilih Tanggal Trans" readonly>
                        <i id="calendarIcon" class="fa fa-calendar text-gray-500 px-3 cursor-pointer hover:text-blue-600"></i>
                    </div>
                    <input type="hidden" id="tgl_trans_value" name="tgl_trans_value">
                </div>

                <div class="col-span-6 md:col-span-2 flex gap-2">
                    <button id="btnTampil" type="button" class="max-w-[120px] w-full bg-blue-600 hover:bg-blue-700 text-white font-semibold px-3 py-2 rounded shadow flex items-center justify-center gap-2 transition duration-150 ease-in-out">
                        <i class="fa fa-search"></i>
                        <span>Tampilkan</span>
                    </button>
                </div>
            </div>
        </form>
    </div>

    <div class="mt-4 relative min-h-[150px]">
        <div class="mb-2 flex gap-2">
            <button id="btnSync" class="bg-indigo-600 hover:bg-indigo-700 text-white px-3 py-2 rounded shadow flex items-center gap-2 transition duration-150 ease-in-out">
                <i class="fa-solid fa-sync"></i> <span>Sync Data MIV</span>
            </button>
            <button id="btnSimpanValidasi" class="bg-blue-600 hover:bg-blue-700 text-white px-3 py-2 rounded shadow flex items-center gap-2 transition duration-150 ease-in-out">
                <i class="fa-solid fa-save"></i> <span>Simpan Validasi</span>
            </button>
            <button id="btnExportExcelTrfVsDebet" class="bg-green-600 hover:bg-green-700 text-white px-3 py-2 rounded shadow flex items-center gap-2 transition duration-150 ease-in-out">
                <i class="fa-solid fa-file-excel"></i> <span>Download Excel Rekap</span>
            </button>
        </div>

        <div class="mt-4 relative">
            <div class="overflow-x-auto w-full">
                <!-- Tabel Rekap / Utama -->
                <table id="table_monrkp_rekonmodiv" class="table-auto border border-gray-300 w-full text-xs display">
                    <thead class="bg-gray-100">
                        <tr>
                            <th rowspan="2" class="px-2 py-1 text-center align-middle border font-bold">NO</th>
                            <th rowspan="2" style="display:none;">URUT</th>
                            <th rowspan="2" style="display:none;">KD_VALIDASI</th>
                            
                            <!-- Kolom Validasi dengan Checkbox Master -->
                            <th rowspan="2" class="px-2 py-1 text-center align-middle border">
                                VALIDASI<br>
                                <input type="checkbox" id="selectAllValidasi" class="cursor-pointer mt-1">
                            </th>

                            <!-- DATA PLN (11 Kolom) -->
                            <th colspan="11" class="px-2 py-1 text-center align-middle border bg-blue-50 text-blue-900 font-bold">
                                DATA PLN
                            </th>

                            <!-- DATA BANK (8 Kolom) -->
                            <th colspan="8" class="px-2 py-1 text-center align-middle border bg-indigo-50 text-indigo-900 font-bold">
                                DATA BANK
                            </th>

                            <!-- DATA VALIDASI (2 Kolom) -->
                            <th colspan="2" class="px-2 py-1 text-center align-middle border bg-indigo-50 text-indigo-900 font-bold">
                                VALIDASI
                            </th>
                        </tr>

                        <!-- Baris Kedua -->
                        <tr>
                            <!-- DATA PLN -->
                            <th class="px-2 py-1 text-center align-middle border">PLN_PRODUK</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_TGLAPPROVE</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_KD_DIST</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_VA</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_NAMA_VA</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_NOUSULAN</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_LBR</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_RPTAG</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_RPBK</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_TGLBAYAR</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_TGLTRANS</th>

                            <!-- DATA BANK -->
                            <th class="px-2 py-1 text-center align-middle border">KODE_BANK</th>
                            <th class="px-2 py-1 text-center align-middle border">NAMA_BANK</th>
                            <th class="px-2 py-1 text-center align-middle border">JENIS</th>
                            <th class="px-2 py-1 text-center align-middle border">DEBET_BANK</th>
                            <th class="px-2 py-1 text-center align-middle border">SELISIH_TRANS</th>
                            <th class="px-2 py-1 text-center align-middle border">KET_BANK</th>
                            <th class="px-2 py-1 text-center align-middle border">STATUS</th>
                            <th class="px-2 py-1 text-center align-middle border">TGL_DEBET_BANK</th>

                            <th class="px-2 py-1 text-center align-middle border">PLN_TGL_VALIDASI</th>
                            <th class="px-2 py-1 text-center align-middle border">PLN_KET_VALIDASI</th>
                        </tr>
                    </thead>
                    <tbody class="text-xs"></tbody>
                </table>
            </div>
        </div>
    </div>
</fieldset>

<!-- Modal Menampilkan Detail -->
<div id="dataModal" class="fixed inset-0 bg-black bg-opacity-50 hidden items-center justify-center z-50">
    <div class="bg-white rounded-lg w-full max-w-full max-h-[90vh] overflow-hidden flex flex-col shadow-xl">
        <div class="flex justify-between items-center p-4 border-b bg-gray-50">
            <h5 class="text-gray-700 font-bold text-lg">Detail Data Modiv MIV
                <span id="detailTitle" class="text-blue-600 font-normal"></span></h5>
            <button id="closeModalBtn" class="text-gray-500 hover:text-gray-700 text-2xl font-bold transition duration-150 ease-in-out">&times;</button>
        </div>
        
        <div class="p-4 flex-1 overflow-auto relative">
            <div class="overflow-x-auto w-full">
                <table id="table_mondaf_rekonmodiv" class="table-auto border border-gray-300 w-full text-xs display">
                    <thead class="bg-gray-100">
                        <tr>
                            <th class="px-2 py-1 text-center align-middle border">NO</th>
                            <th class="px-2 py-1 text-center align-middle border">TANGGAL_TRANS</th>
                            <th class="px-2 py-1 text-center align-middle border">KODE_BANK</th>
                            <th class="px-2 py-1 text-center align-middle border">REF_NUMBER</th>
                            <th class="px-2 py-1 text-center align-middle border">NO_VA</th>
                            <th class="px-2 py-1 text-center align-middle border">JENIS</th>
                            <th class="px-2 py-1 text-center align-middle border">NOMINAL</th>
                            <th class="px-2 py-1 text-center align-middle border">KETERANGAN</th>
                            <th class="px-2 py-1 text-center align-middle border">STATUS</th>
                        </tr>
                    </thead>
                    <tbody class="text-xs"></tbody>
                </table>
            </div>
        </div>
        
        <div class="p-4 border-t flex justify-end bg-gray-50">
            <button id="closeModalBtn2" class="bg-gray-500 hover:bg-gray-600 text-white px-3 py-2 rounded shadow transition duration-150 ease-in-out">Tutup</button>
        </div>
    </div>
</div>

<script>
    // Export Excel Detail
    const formatRibuan = (angka) => new Intl.NumberFormat('id-ID').format(angka);

    function showSpinner() {
        const spinner = document.getElementById('spinnerOverlay');
        if (spinner) {
            spinner.classList.remove('hidden');
            spinner.classList.add('flex');
        }
    }

    function hideSpinner() {
        const spinner = document.getElementById('spinnerOverlay');
        if (spinner) {
            spinner.classList.add('hidden');
            spinner.classList.remove('flex');
        }
    }

    const CONTEXT_PATH = "${pageContext.request.contextPath}";

    function getContextPath() {
        return CONTEXT_PATH;
    }
    
    function formatNumber(value, fractionDigits = 0) {
        if (value === null || value === undefined || String(value).trim() === '') return '0';
        let cleanValue = String(value).replace(/\./g, '').replace(/,/g, '.');
        const number = parseFloat(cleanValue);
        if (isNaN(number)) return value;

        return number.toLocaleString('id-ID', {
            minimumFractionDigits: fractionDigits,
            maximumFractionDigits: fractionDigits
        });
    }

    function showMessageDlg(label, text) {
        if (text === undefined) {
            text = label;
            label = "Info";
        }

        let modal = document.getElementById("globalMessageModal");
        let messageLabel = document.getElementById("globalMessagelabel");
        let messageIcon = document.getElementById("globalMessageIcon");
        let labelText = document.getElementById("globalLabelText");
        let messageText = document.getElementById("globalMessageText");

        if (modal && messageLabel && messageIcon && labelText && messageText) {
            let icon = "";
            let cleanLabel = label.trim().toLowerCase();

            if (cleanLabel === 'warning') {
                icon = "⚠️";
                messageLabel.className = "text-base font-semibold text-amber-500 flex items-center gap-1.5";
                messageIcon.className = "text-sm";
            } else if (cleanLabel === 'error') {
                icon = "❌";
                messageLabel.className = "text-base font-semibold text-red-600 flex items-center gap-1.5";
                messageIcon.className = "text-xs";
            } else {
                icon = "ℹ️";
                messageLabel.className = "text-base font-semibold text-blue-700 flex items-center gap-1.5";
                messageIcon.className = "text-sm";
            }

            messageIcon.textContent = icon;
            labelText.textContent = label;
            messageText.textContent = text;
            
            modal.classList.remove("hidden");
            modal.classList.add("flex");
        } else {
            alert(label + ": " + text);
        }
    }

    function showConfirmDlg(text, onYesCallback) {
        let modal = document.getElementById("globalMessageModal");
        let messageLabel = document.getElementById("globalMessagelabel");
        let messageIcon = document.getElementById("globalMessageIcon");
        let labelText = document.getElementById("globalLabelText");
        let messageText = document.getElementById("globalMessageText");
        let closeBtn = document.getElementById("globalCloseModalBtn");

        if (modal && messageText) {
            messageIcon.textContent = "❓";
            messageLabel.className = "text-base font-semibold text-blue-600 flex items-center gap-1.5";
            labelText.textContent = "Konfirmasi";
            messageText.textContent = text;

            let footerDiv = closeBtn.parentElement;
            
            let yesBtn = document.getElementById("globalYesModalBtn");
            if (!yesBtn) {
                yesBtn = document.createElement("button");
                yesBtn.id = "globalYesModalBtn";
                yesBtn.className = "bg-blue-600 hover:bg-blue-700 text-white text-sm px-3 py-1.5 rounded-lg transition duration-150 mr-2";
                yesBtn.textContent = "Ya";
                footerDiv.insertBefore(yesBtn, closeBtn);
            }

            closeBtn.textContent = "Batal";

            let newYesBtn = yesBtn.cloneNode(true);
            yesBtn.parentNode.replaceChild(newYesBtn, yesBtn);

            let newCloseBtn = closeBtn.cloneNode(true);
            closeBtn.parentNode.replaceChild(newCloseBtn, closeBtn);

            newYesBtn.addEventListener("click", function() {
                closeGlobalModal();
                resetModalToDefault();
                if (typeof onYesCallback === "function") {
                    onYesCallback();
                }
            });

            newCloseBtn.addEventListener("click", function() {
                closeGlobalModal();
                resetModalToDefault();
            });

            modal.classList.remove("hidden");
            modal.classList.add("flex");
        } else {
            if (confirm(text)) {
                if (typeof onYesCallback === "function") onYesCallback();
            }
        }
    }

    function resetModalToDefault() {
        let closeBtn = document.getElementById("globalCloseModalBtn");
        let yesBtn = document.getElementById("globalYesModalBtn");
        
        if (closeBtn) {
            closeBtn.textContent = "Close";
            let freshCloseBtn = closeBtn.cloneNode(true);
            closeBtn.parentNode.replaceChild(freshCloseBtn, closeBtn);
            freshCloseBtn.addEventListener("click", closeGlobalModal);
        }
        
        if (yesBtn) {
            yesBtn.remove();
        }
    }

    function closeGlobalModal() {
        let modal = document.getElementById("globalMessageModal");
        if (modal) {
            modal.classList.remove("flex");
            modal.classList.add("hidden");
        }
    }

    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape") {
            closeGlobalModal();
        }
    });
    
    let table_rekap_modiv = null;

    document.addEventListener('DOMContentLoaded', function() {
        
        // 1) Modal Setup Detail
        const modal = document.getElementById('dataModal');
        const closeBtns = [document.getElementById('closeModalBtn'), document.getElementById('closeModalBtn2')];

        closeBtns.forEach(btn => {
            if(btn && modal) btn.addEventListener('click', () => {
                modal.classList.add('hidden');
                modal.classList.remove('flex');
            });
        });

        document.getElementById("globalCloseModalBtn").addEventListener("click", closeGlobalModal);

        // 2) Flatpickr Date Picker
        const tglTrans = document.getElementById('tgl_trans');
        const tglTransValue = document.getElementById('tgl_trans_value');
        const calendarIcon = document.getElementById('calendarIcon');

        const fp = flatpickr(tglTrans, {
            locale: "id",
            dateFormat: "d-m-Y",
            defaultDate: new Date(),
            onChange: function(selectedDates, dateStr, instance) {
                const date = selectedDates[0];
                if(date) {
                    const yyyy = date.getFullYear();
                    const mm = String(date.getMonth() + 1).padStart(2,'0');
                    const dd = String(date.getDate()).padStart(2,'0');
                    tglTransValue.value = yyyy + mm + dd;
                }
            },
            onReady: function(selectedDates, dateStr, instance) {
                const date = selectedDates[0];
                if(date) {
                    const yyyy = date.getFullYear();
                    const mm = String(date.getMonth() + 1).padStart(2,'0');
                    const dd = String(date.getDate()).padStart(2,'0');
                    tglTransValue.value = yyyy + mm + dd;
                }
            }
        });

        if (calendarIcon) {
            calendarIcon.addEventListener('click', () => fp.open());
        }
        
        // 3) DataTables Rekap dengan Penyesuaian Lebar Stabil
        table_rekap_modiv = $('#table_monrkp_rekonmodiv').DataTable({
            processing: true,
            serverSide: false,
            scrollX: true,
            scrollY: '55vh',
            scrollCollapse: true,
            paging: false,
            ordering: true,
            order: [[1, 'asc']],
            searching: true,
            autoWidth: false,
            info: true,
            ajax: {
                url: getContextPath() + '/dashboard-modiv',
                type: 'POST',
                data: function (d) {
                    d.tanggal = $('#tgl_trans_value').val();
                },
                dataSrc: function (json) {
                    hideSpinner();
                    var actualData = json.data ? json.data : json;
                    if (!Array.isArray(actualData)) {
                        return [];
                    }
                    return actualData;
                },
                error: function (xhr, error, thrown) {
                    hideSpinner();
                    showMessageDlg("Error", "Gagal memuat data dari server.");
                }
            },
            columns: [
                {
                    data: null,
                    render: function (data, type, row, meta) {
                        if (row.URUT == 5 || row.urut == 5) return '';
                        return meta.row + 1;
                    },
                    width: '30px',
                    className: 'text-center align-middle'
                },
                {
                    data: 'URUT',
                    visible: false,
                    defaultContent: '',
                    type: 'num',
                    render: function(data, type, row) {
                        let val = parseInt(data) || 0;
                        if (type === 'sort' || type === 'type') {
                            if (val === 0 || val === 5) {
                                return 999999;
                            }
                            return val;
                        }
                        return data;
                    }
                },
                { data: 'KD_VALIDASI', visible: false, defaultContent: '' },
                {
                    data: 'KD_VALIDASI',
                    className: 'text-center align-middle',
                    render: function(data, type, row) {
                        if (row.URUT == 5 || row.urut == 5) return '';
                        let isChecked = (data == 1 || data === '1' || data === true) ? 'checked' : '';
                        return `<input type="checkbox" class="row-validasi cursor-pointer" \${isChecked}>`;
                    }
                },
                { data: 'PLN_PRODUK', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_TGLAPPROVE', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_KD_DIST', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_VA', defaultContent: '', className: 'text-left align-middle' },
                { data: 'PLN_NAMA_VA', defaultContent: '', className: 'text-left align-middle' },
                { data: 'PLN_NOUSULAN', defaultContent: '', className: 'text-left align-middle' },
                {
                    data: 'PLN_LBR',
                    render: function(data) { return formatNumber(data); },
                    className: 'text-right align-middle'
                },
                {
                    data: 'PLN_RPTAG',
                    render: function(data) { return formatNumber(data); },
                    className: 'text-right align-middle'
                },
                {
                    data: 'PLN_RPBK',
                    render: function(data) { return formatNumber(data); },
                    className: 'text-right align-middle'
                },
                { data: 'PLN_TGLBAYAR', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_TGLTRANS', defaultContent: '', className: 'text-center align-middle' },
                { data: 'KODE_BANK', defaultContent: '', className: 'text-center align-middle' },
                { data: 'NAMA_BANK', defaultContent: '', className: 'text-left align-middle' },
                { data: 'JENIS', defaultContent: '', className: 'text-center align-middle' },
                {
                    data: 'DEBET_BANK',
                    render: function(data) { return formatNumber(data); },
                    className: 'text-right align-middle'
                },
                {
                    data: 'SELISIH_TRANS',
                    render: function(data) { return formatNumber(data); },
                    className: 'text-right align-middle'
                },
                { data: 'KET_BANK', defaultContent: '', className: 'text-left align-middle' },
                { data: 'STATUS', defaultContent: '', className: 'text-center align-middle' },
                { data: 'TGL_DEBET_BANK', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_TGL_VALIDASI', defaultContent: '', className: 'text-center align-middle' },
                { data: 'PLN_KET_VALIDASI', defaultContent: '', className: 'text-center align-middle' }
            ],
            rowCallback: function(row, data) {
                if (data.URUT == 5 || data.urut == 5) {
                    $(row).addClass('bg-gray-100 font-bold text-blue-900');
                }
            },
            initComplete: function(settings, json) {
                setTimeout(function() {
                    if (table_rekap_modiv) table_rekap_modiv.columns.adjust().draw();
                }, 300);
            },
            drawCallback: function() {
                $('#selectAllValidasi').prop('checked', false);
                setTimeout(function() {
                    if (table_rekap_modiv) table_rekap_modiv.columns.adjust();
                }, 150);
            }
        });

        // 🛠️ Auto Adjust Saat Window Diubah Ukurannya
        window.addEventListener('resize', function() {
            if (table_rekap_modiv) {
                setTimeout(function() {
                    table_rekap_modiv.columns.adjust();
                }, 200);
            }
        });

        // 4) Event Checkbox "Select All" Validasi (Header)
        $('#selectAllValidasi').on('click', function() {
            let isChecked = $(this).prop('checked');
            table_rekap_modiv.$('.row-validasi').prop('checked', isChecked);
        });

        // 5) Event Checkbox Per Baris
        $('#table_monrkp_rekonmodiv').on('change', '.row-validasi', function() {
            let totalCheckboxes = table_rekap_modiv.$('.row-validasi').length;
            let checkedCheckboxes = table_rekap_modiv.$('.row-validasi:checked').length;
            $('#selectAllValidasi').prop('checked', totalCheckboxes > 0 && totalCheckboxes === checkedCheckboxes);
        });

        // 6) Event Handler Tombol Simpan Validasi
        $('#btnSimpanValidasi').on('click', function() {
            let uncheckedData = [];
            let checkedData = [];

            table_rekap_modiv.rows().every(function(rowIdx, tableLoop, rowLoop) {
                let data = this.data();
                if (data.URUT == 5 || data.urut == 5) return;

                let rowNode = this.node();
                let isChecked = $(rowNode).find('.row-validasi').is(':checked');

                let item = {
                    no_va: data.VA,
                    tgl_trans: data.PLN_TGLTRANS || $('#tgl_trans_value').val(),
                    kd_validasi: isChecked ? 1 : 0
                };

                if (!isChecked) {
                    uncheckedData.push(item);
                } else {
                    checkedData.push(item);
                }
            });

            if (uncheckedData.length === 0 && checkedData.length === 0) {
                showMessageDlg("Warning", "Tidak ada data untuk disimpan.");
                return;
            }

            if (uncheckedData.length > 0) {
                $('#inputKetValidasi').val('');
                let modalKet = document.getElementById('ketValidasiModal');
                modalKet.classList.remove('hidden');
                modalKet.classList.add('flex');
            } else {
                showConfirmDlg("Apakah Anda yakin ingin menyimpan validasi semua data yang tercentang?", function() {
                    kirimDataValidasi(checkedData, null);
                });
            }
        });

        // Event Tutup Modal Keterangan
        $('#closeKetModalBtn, #batalKetBtn').on('click', function() {
            let modalKet = document.getElementById('ketValidasiModal');
            modalKet.classList.add('hidden');
            modalKet.classList.remove('flex');
        });

        // Event Tombol Simpan di dalam Modal Keterangan
        $('#prosesSimpanKetBtn').on('click', function() {
            let keterangan = $('#inputKetValidasi').val().trim();
            if (!keterangan) {
                showMessageDlg("Warning", "Keterangan wajib diisi untuk data yang tidak valid (di-uncheck)!");
                return;
            }

            let uncheckedData = [];
            let checkedData = [];

            table_rekap_modiv.rows().every(function(rowIdx, tableLoop, rowLoop) {
                let data = this.data();
                if (data.URUT == 5 || data.urut == 5) return;

                let rowNode = this.node();
                let isChecked = $(rowNode).find('.row-validasi').is(':checked');

                let item = {
                    no_va: data.VA,
                    tgl_trans: data.PLN_TGLTRANS || $('#tgl_trans_value').val(),
                    kd_validasi: isChecked ? 1 : 0
                };

                if (!isChecked) {
                    uncheckedData.push(item);
                } else {
                    checkedData.push(item);
                }
            });

            let modalKet = document.getElementById('ketValidasiModal');
            modalKet.classList.add('hidden');
            modalKet.classList.remove('flex');

            showSpinner();
            $.ajax({
                url: getContextPath() + '/dashboard-modiv',
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify({
                    act: 'updateValidasi',
                    keterangan: keterangan,
                    items: uncheckedData
                }),
                success: function(response) {
                    if (checkedData.length > 0) {
                        $.ajax({
                            url: getContextPath() + '/dashboard-modiv',
                            type: 'POST',
                            contentType: 'application/json',
                            data: JSON.stringify({
                                act: 'updateValidasi',
                                keterangan: null,
                                items: checkedData
                            }),
                            success: function(res2) {
                                hideSpinner();
                                showMessageDlg("Informasi", "Data tidak valid dan sisa data valid berhasil disimpan.");
                                table_rekap_modiv.ajax.reload(function() {
                                    setTimeout(() => table_rekap_modiv.columns.adjust(), 100);
                                });
                            },
                            error: function() {
                                hideSpinner();
                                showMessageDlg("Error", "Gagal menyimpan sisa data yang tercentang.");
                                table_rekap_modiv.ajax.reload(function() {
                                    setTimeout(() => table_rekap_modiv.columns.adjust(), 100);
                                });
                            }
                        });
                    } else {
                        hideSpinner();
                        let msg = response.code_message || "Data tidak valid berhasil disimpan.";
                        showMessageDlg("Informasi", msg);
                        table_rekap_modiv.ajax.reload(function() {
                            setTimeout(() => table_rekap_modiv.columns.adjust(), 100);
                        });
                    }
                },
                error: function(xhr) {
                    hideSpinner();
                    showMessageDlg("Error", "Terjadi kesalahan saat menyimpan data tidak valid.");
                }
            });
        });

        function kirimDataValidasi(dataList, keterangan) {
            showSpinner();
            $.ajax({
                url: getContextPath() + '/dashboard-modiv',
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify({
                    act: 'updateValidasi',
                    keterangan: keterangan,
                    items: dataList
                }),
                success: function(response) {
                    hideSpinner();
                    let msg = response.code_message || "Validasi data berhasil disimpan.";
                    showMessageDlg("Informasi", msg);
                    table_rekap_modiv.ajax.reload(function() {
                        setTimeout(() => table_rekap_modiv.columns.adjust(), 100);
                    });
                },
                error: function(xhr) {
                    hideSpinner();
                    showMessageDlg("Error", "Terjadi kesalahan saat menyimpan data validasi.");
                }
            });
        }

        // 7) Event Handler Tombol Tampilkan
        $('#btnTampil').on('click', function () {
            if (!$('#tgl_trans_value').val()) {
                showMessageDlg("Warning", "Silakan pilih Tanggal Transaksi terlebih dahulu!");
                return;
            }

            showSpinner();  
            table_rekap_modiv.ajax.reload(function(json) {
                setTimeout(function() {
                    if (table_rekap_modiv) {
                        table_rekap_modiv.columns.adjust();
                    }
                }, 150);
            });
        });

        // 8) Event Handler Tombol Sync MIV
        $('#btnSync').on('click', function () {
            const tanggal = $('#tgl_trans_value').val();
            if (!tanggal) {
                showMessageDlg("Warning", "Silakan pilih Tanggal Transaksi terlebih dahulu!");
                return;
            }

            showConfirmDlg("Apakah Anda ingin melakukan sinkronisasi data ke database MIV untuk tanggal " + tanggal + "?", function() {
                showSpinner();
                $.ajax({
                    url: getContextPath() + '/dashboard-modiv',
                    type: 'POST',
                    data: { act: 'syncAndRead', tanggal: tanggal },
                    success: function(response) {
                        hideSpinner();
                        let msg = response.code_message || "Sinkronisasi data ke MIV berhasil dilakukan.";
                        showMessageDlg("Informasi", msg);
                        table_rekap_modiv.ajax.reload(function() {
                            setTimeout(function() {
                                if (table_rekap_modiv) table_rekap_modiv.columns.adjust();
                            }, 150);
                        });
                    },
                    error: function(xhr) {
                        hideSpinner();
                        showMessageDlg("Error", "Terjadi kesalahan saat sinkronisasi data ke database MIV.");
                    }
                });
            });
        });

        $('#btnExportExcelTrfVsDebet').on('click', async function () {
            //showMessageDlg("Info", "Fitur Export Excel sedang diproses.");
            const btn = $(this);
            let totalLoaded = 0;

            showSpinner();

            btn.prop('disabled', true).html('<i class="fa fa-spinner fa-spin"></i> <span>Memuat...</span>');

            if (!tgl_trans) {
                if (typeof showMessageDlg === "function") {
                    showMessageDlg("Warning", "Silakan lengkapi filter terlebih dahulu! (Tanggal Transaksi)");
                } else {
                    alert("Silakan lengkapi filter terlebih dahulu!");
                }
                btn.prop('disabled', false).html('<i class="fa fa-file-excel"></i> <span>Export Detail Per-UPI</span>');
                hideSpinner();
                return;
            }

            // Helper parsing angka format Indonesia maupun standar agar tersimpan sebagai Number murni di Excel
            const parseIdNumber = (val) => {
                if (typeof val === 'number') return Number.isFinite(val) ? val : 0;
                if (val == null) return 0;
                const str = String(val).trim();
                if (!str) return 0;

                if (str.includes(',') && str.includes('.')) {
                    const cleaned = str.replace(/\./g, '').replace(',', '.');
                    const num = parseFloat(cleaned);
                    return Number.isFinite(num) ? num : 0;
                }

                if (str.includes(',')) {
                    const cleaned = str.replace(',', '.');
                    const num = parseFloat(cleaned);
                    return Number.isFinite(num) ? num : 0;
                }

                const dotParts = str.split('.');
                if (dotParts.length > 2) {
                    const num = parseFloat(str.replace(/\./g, ''));
                    return Number.isFinite(num) ? num : 0;
                }

                const num = parseFloat(str);
                return Number.isFinite(num) ? num : 0;
            };

            try {
                const headers = {
                    TANGGAL          : 'TANGGAL', TANGGAL_TRANS    : 'TANGGAL_TRANS', KODE_BANK        : 'KODE_BANK',
                    CORPORATE        : 'CORPORATE', REF_NUMBER       : 'REF_NUMBER', SEQ_NUMBER       : 'SEQ_NUMBER',
                    NO_ACCOUNT       : 'NO_ACCOUNT', NO_VA            : 'NO_VA', JENIS            : 'JENIS', CURRENCY         : 'CURRENCY',
                    NOMINAL          : 'NOMINAL', KETERANGAN       : 'KETERANGAN', CREATE_DATE      : 'CREATE_DATE', 
                    CREDIT           : 'CREDIT', DEBIT            : 'DEBIT', FLAG             : 'FLAG', 
                    NO_URUT          : 'NO_URUT', STATUS           : 'STATUS', PLN_PRODUK       : 'PLN_PRODUK',
                    PLN_NOUSULAN     : 'PLN_NOUSULAN', PLN_TGLUSULAN    : 'PLN_TGLUSULAN', 
                    PLN_KD_DIST      : 'PLN_KD_DIST', PLN_VA           : 'PLN_VA', PLN_NAMA_VA      : 'PLN_NAMA_VA', 
                    PLN_LBR          : 'PLN_LBR', 
                    PLN_RPTAG        : 'PLN_RPTAG', PLN_RPBK         : 'PLN_RPBK', SELISIH          : 'SELISIH',
                    PLN_TGLBAYAR     : 'PLN_TGLBAYAR', 
                    PLN_TGLTRANS     : 'PLN_TGLTRANS', PLN_TGLAPPROVE   : 'PLN_TGLAPPROVE', 
                    PLN_KD_VALIDASI  : 'PLN_KD_VALIDASI', PLN_TGL_VALIDASI : 'PLN_TGL_VALIDASI', 
                    PLN_KET_VALIDASI : 'PLN_KET_VALIDASI', SELISIH_BK       : 'SELISIH_BK', TGLINSERT        : 'TGLINSERT'
                };
                
                let totalRecords = 0;

                const pageSize = 1000;
                let start = 0;
                let allData = [];
                let drawCounter = 1;

                const numericFields = ['NOMINAL', 'CREDIT', 'DEBIT', 'PLN_LBR', 'PLN_RPTAG', 'PLN_RPBK', 'SELISIH', 'SELISIH_BK'];
                const sumColumns    = ['NOMINAL', 'CREDIT', 'DEBIT', 'PLN_LBR', 'PLN_RPTAG', 'PLN_RPBK', 'SELISIH', 'SELISIH_BK'];

                while (true) {
                    const params = new URLSearchParams();
                    params.append('act', 'detailData');
                    params.append('tanggal', $('#tgl_trans_value').val());
                    params.append('start', start);
                    params.append('length', pageSize);
                    params.append('draw', drawCounter++);

                    const response = await fetch(getContextPath() + '/dashboard-modiv', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: params.toString()
                    });

                    if (!response.ok) {
                        const errorText = await response.text();
                        throw new Error('Status: ' + response.status + '\n' + errorText);
                    }

                    const json = await response.json();
                    const data = json.data;
                    totalRecords = json.recordsTotal || 0;
                    
                    if (!data || data.length === 0) break;

                    const formatted = data.map((item) => {
                        const row = {};
                        Object.keys(headers).forEach(key => {
                            if (key === 'SELISIH') return;
                            if (numericFields.includes(key)) {
                                row[key] = parseIdNumber(item[key]);
                            } else {
                                row[key] = String(item[key] ?? '');
                            }
                        });
                        row['SELISIH'] = parseIdNumber(row['DEBIT']) - parseIdNumber(row['PLN_RPTAG']);
                        return row;
                    });

                    allData = allData.concat(formatted);
                    totalLoaded += data.length;
                    
                    btn.html('<i class="fa fa-spinner fa-spin"></i> <span>Memuat... (' + formatRibuan(totalLoaded) + "/" + formatRibuan(totalRecords) + " data)</span>");
                    await new Promise(resolve => setTimeout(resolve, 10));

                    if (data.length < pageSize || totalLoaded >= totalRecords) break;
                    start += pageSize;
                }

                if (allData.length === 0) {
                    if (typeof showMessageDlg === "function") {
                        showMessageDlg("Warning", "Tidak ada data untuk diekspor!");
                    } else {
                        alert("Tidak ada data untuk diekspor!");
                    }
                    btn.prop('disabled', false).html('<i class="fa fa-file-excel"></i> <span>Export Detail Per-UPI</span>');
                    hideSpinner();
                    return;
                }

                const now = new Date();
                const timestamp = String(now.getDate()).padStart(2, '0') + "/" + 
                                String(now.getMonth() + 1).padStart(2, '0') + "/" + 
                                now.getFullYear() + " " + 
                                String(now.getHours()).padStart(2, '0') + ":" + 
                                String(now.getMinutes()).padStart(2, '0') + ":" + 
                                String(now.getSeconds()).padStart(2, '0');

                const workbook = new ExcelJS.Workbook();
                const worksheet = workbook.addWorksheet('Detail Rekon');

                worksheet.getCell('B1').value = "MANAGEMENT INSTANSI VERTIKAL";
                worksheet.getCell('B2').value = "REKONSILIASI PELUNASAN PLN VS DEBET BANK";
                worksheet.getCell('B3').value = "TANGGAL DOWNLOAD";
                worksheet.getCell('C3').value = ": " + timestamp;

                ['B1', 'B2'].forEach(cellRef => {
                    worksheet.getCell(cellRef).font = { bold: true, size: 12, name: 'Arial' };
                });
                for (let i = 3; i <= 4; i++) {
                    worksheet.getCell('B' + i).font = { bold: true, name: 'Arial' };
                }

                // --- PENGATURAN HEADER BERTINGKAT (BARIS 5 & BARIS 6) ---
                const headerKeys = Object.keys(headers);
                const totalCols = headerKeys.length + 1;

                const bankStartCol = headerKeys.indexOf('TANGGAL_TRANS') + 2;
                const bankEndCol   = headerKeys.indexOf('FLAG') + 2;
                const plnStartCol  = headerKeys.indexOf('NO_URUT') + 2;
                const plnEndCol    = totalCols;

                const topHeaderRow = worksheet.getRow(5);
                const subHeaderRow = worksheet.getRow(6);
                topHeaderRow.height = 22;
                subHeaderRow.height = 22;

                subHeaderRow.values = ['NO', ...headerKeys.map(k => headers[k].trim())];

                worksheet.mergeCells(5, 1, 6, 1);
                topHeaderRow.getCell(1).value = 'NO';

                worksheet.mergeCells(5, 2, 6, 2);
                topHeaderRow.getCell(2).value = 'TANGGAL';

                if (bankEndCol >= bankStartCol) {
                    worksheet.mergeCells(5, bankStartCol, 5, bankEndCol);
                    topHeaderRow.getCell(bankStartCol).value = 'DATA BANK';
                }

                if (plnEndCol >= plnStartCol) {
                    worksheet.mergeCells(5, plnStartCol, 5, plnEndCol);
                    topHeaderRow.getCell(plnStartCol).value = 'DATA PLN';
                }

                const thinBorder = {
                    top: { style: 'thin', color: { argb: 'D9D9D9' } },
                    left: { style: 'thin', color: { argb: 'D9D9D9' } },
                    bottom: { style: 'thin', color: { argb: 'D9D9D9' } },
                    right: { style: 'thin', color: { argb: 'D9D9D9' } }
                };

                const headerFillColor = '1F4E78';

                [topHeaderRow, subHeaderRow].forEach((row, idx) => {
                    row.eachCell({ includeEmpty: true }, (cell, colNumber) => {
                        if (colNumber < 1 || colNumber > totalCols) return;
                        cell.font = { bold: true, color: { argb: 'FFFFFF' }, name: 'Arial', size: 10 };
                        cell.fill = {
                            type: 'pattern',
                            pattern: 'solid',
                            fgColor: { argb: idx === 0 ? '16365D' : headerFillColor }
                        };
                        cell.alignment = { horizontal: 'center', vertical: 'middle' };
                        cell.border = thinBorder;
                    });
                });

                // --- ISI DATA MULAI BARIS 7 ---
                const dataStartRow = 7;

                allData.forEach((item, index) => {
                    const rowValues = [
                        index + 1,
                        ...headerKeys.map(key => item[key])
                    ];
                    
                    const addedRow = worksheet.addRow(rowValues);

                    addedRow.eachCell({ includeEmpty: true }, (cell, colNumber) => {
                        cell.font = { name: 'Arial', size: 10 };
                        cell.border = thinBorder;
                        
                        const headerKeyName = headerKeys[colNumber - 2]; 
                        if (numericFields.includes(headerKeyName)) {
                            cell.value = Number(cell.value) || 0;
                            cell.numFmt = '#,##0';
                            cell.alignment = { horizontal: 'right', vertical: 'middle' };
                        } else if (['PLN_NAMA_VA', 'KETERANGAN'].includes(headerKeyName)) {
                            cell.alignment = { horizontal: 'left', vertical: 'middle' };
                        } else {
                            cell.alignment = { horizontal: 'center', vertical: 'middle' };
                        }
                    });
                });

                // --- HITUNG TOTAL MANUAL & ISI BARIS TOTAL PALING BAWAH ---
                const columnTotals = {};
                sumColumns.forEach(colKey => {
                    columnTotals[colKey] = allData.reduce((acc, row) => acc + (Number(row[colKey]) || 0), 0);
                });

                const dataEndRow = dataStartRow + allData.length - 1;
                const totalRowNumber = dataEndRow + 1;
                const totalRow = worksheet.getRow(totalRowNumber);
                totalRow.height = 22;

                totalRow.getCell(1).value = 'TOTAL';

                headerKeys.forEach((key, idx) => {
                    const excelColNum = idx + 2;
                    const cell = totalRow.getCell(excelColNum);

                    if (sumColumns.includes(key)) {
                        cell.value = Number(columnTotals[key]) || 0;
                        cell.numFmt = '#,##0';
                        cell.alignment = { horizontal: 'right', vertical: 'middle' };
                    } else {
                        cell.alignment = { horizontal: 'center', vertical: 'middle' };
                    }
                });

                // Warna background & font baris TOTAL disamakan dengan header sub-kolom (#1F4E78)
                totalRow.eachCell({ includeEmpty: true }, (cell, colNumber) => {
                    if (colNumber < 1 || colNumber > totalCols) return;
                    cell.font = { bold: true, color: { argb: 'FFFFFF' }, name: 'Arial', size: 10 };
                    cell.fill = {
                        type: 'pattern',
                        pattern: 'solid',
                        fgColor: { argb: headerFillColor }
                    };
                    cell.border = {
                        top: { style: 'thin', color: { argb: 'FFFFFF' } },
                        bottom: { style: 'double', color: { argb: 'FFFFFF' } },
                        left: { style: 'thin', color: { argb: 'FFFFFF' } },
                        right: { style: 'thin', color: { argb: 'FFFFFF' } }
                    };
                    if (colNumber === 1) {
                        cell.alignment = { horizontal: 'center', vertical: 'middle' };
                    }
                });

                // Hitung lebar kolom mulai baris 6 ke bawah (termasuk baris TOTAL)
                worksheet.columns.forEach(column => {
                    let maxLen = 0;
                    column.eachCell({ includeEmpty: false }, cell => {
                        if (cell.row >= 6) {
                            const rawVal = cell.value != null ? String(cell.value) : '';
                            if (rawVal.length > maxLen) maxLen = rawVal.length;
                        }
                    });
                    column.width = Math.min(Math.max(maxLen + 4, 12), 40);
                });

                const buffer = await workbook.xlsx.writeBuffer();
                const blob = new Blob([buffer], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' });
                const link = document.createElement('a');
                link.href = URL.createObjectURL(blob);
                link.download = 'MIV_REKON_FLINGL_VS_DEBET_BANK.xlsx';
                document.body.appendChild(link);
                link.click();
                document.body.removeChild(link);
                URL.revokeObjectURL(link.href);
            } catch (error) {
                console.error("Export Error: ", error);
                if (typeof showMessageDlg === "function") {
                    showMessageDlg("Error", "Gagal melakukan export data detail: " + error.message);
                } else {
                    alert("Gagal melakukan export data detail: " + error.message);
                }
            } finally {
                btn.prop('disabled', false).html('<i class="fa fa-file-excel"></i> <span>Export Detail Per-UPI</span>');
                hideSpinner();
            }
        });
    });
</script>