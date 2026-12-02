package com.example.controller;

import com.example.service.DbService;
import com.example.service.DbModivService;
import com.example.service.DashboardModivService;
import com.example.utils.HttpStatusHelper;
import com.example.utils.LoggerUtil;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "DashboardModivController", urlPatterns = {"/dashboard-modiv"})
public class DashboardModivController extends HttpServlet {

    private DashboardModivService serviceModiv;
    private static final Logger logger = LoggerUtil.getLogger(DashboardModivController.class);
    private final Gson gson = new Gson();

    @Override
    public void init() throws ServletException {
        super.init();
        try {
            // Inisialisasi dua database berbeda (MIV & Modiv)
            DbService dbMivService = new DbService();
            DbModivService dbModivService = new DbModivService();
            
            // Masukkan kedua DataSource ke constructor DashboardModivService
            serviceModiv = new DashboardModivService(dbMivService.getDataSource(), dbModivService.getDataSource());
            
            logger.info("[INIT] Koneksi dual database (MIV & Modiv) berhasil diinisialisasi.");
        } catch (Exception e) {
            logger.log(Level.SEVERE, "[INIT ERROR] Gagal inisialisasi koneksi dual database di init()", e);
            throw new ServletException("Gagal inisialisasi koneksi dual database", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String act = req.getParameter("act");
        
        // Jika act tidak ada di parameter query/form, cek di JSON Body (jika request berupa JSON)
        if (act == null || act.trim().isEmpty()) {
            try {
                StringBuilder sb = new StringBuilder();
                try (BufferedReader reader = req.getReader()) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        sb.append(line);
                    }
                }
                if (sb.length() > 0) {
                    JsonObject jsonBody = JsonParser.parseString(sb.toString()).getAsJsonObject();
                    if (jsonBody.has("act")) {
                        act = jsonBody.get("act").getAsString();
                    }
                }
            } catch (Exception ignored) {}
        }

        logger.info("[POST REQUEST] Parameter act diterima: " + act);

        if ("detailData".equalsIgnoreCase(act)) {
            handleGetDetailData(req, resp);
            return;
        } else if ("syncAndRead".equalsIgnoreCase(act)) {
            handleSyncAndRead(req, resp);
            return;
        } else if ("updateValidasi".equalsIgnoreCase(act)) {
            handleUpdateValidasi(req, resp);
            return;
        }

        prosesDashboardModiv(req, resp);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String act = req.getParameter("act");
        logger.info("[GET REQUEST] Parameter act diterima: " + act);

        if (act != null && !act.trim().isEmpty()) {
            doPost(req, resp);
            return;
        }

        logger.info("[GET VIEW] Mengarahkan ke halaman JSP mon04_rekon_p2apst_vs_modiv.jsp");
        req.getRequestDispatcher("/views/monitoring/mon04_rekon_p2apst_vs_modiv.jsp").forward(req, resp);
    }

    // 3. Proses Data Utama Dashboard Modiv (Membaca dari Package Procedure RefCursor)
    private void prosesDashboardModiv(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String tanggalTrans = req.getParameter("tanggal");
        logger.info("[PROSES UTAMA] Parameter 'tanggal' yang diterima dari UI: " + tanggalTrans);

        if (tanggalTrans == null || tanggalTrans.trim().isEmpty()) {
            tanggalTrans = "20260813"; 
            logger.warning("[PROSES UTAMA] Parameter 'tanggal' kosong, menggunakan default: " + tanggalTrans);
        }

        String vblnUsulan = tanggalTrans.length() >= 6 ? tanggalTrans.substring(0, 6) : "202608";

        int vkode = 200; 
        int draw = 1;
        String drawParam = req.getParameter("draw");
        if (drawParam != null && !drawParam.trim().isEmpty()) {
            try {
                draw = Integer.parseInt(drawParam);
            } catch (NumberFormatException e) {
                logger.warning("[PROSES UTAMA] Format parameter 'draw' tidak valid, di-set ke default 1");
            }
        }

        List<Map<String, Object>> data = Collections.emptyList();
        int totalCount = 0;
        List<String> pesanMsg = new ArrayList<>();

        try {
            logger.info("[SERVICE CALL] Memanggil Stored Procedure monlap_rekonflag_p2apst_vs_modiv_perva dengan vblnUsulan=" + vblnUsulan + " dan vtglFlag=" + tanggalTrans);
            
            data = serviceModiv.getMonlapRekonFlagGrid(vblnUsulan, tanggalTrans, pesanMsg, new ArrayList<>());

            if (data == null) {
                data = new ArrayList<>();
                vkode = 400;
                logger.warning("[SERVICE FAILED] Gagal mengambil data grid rekonsiliasi dari procedure.");
            } else {
                totalCount = data.size();
                vkode = 200;
                logger.info("[SERVICE SUCCESS] Berhasil membaca data grid. Jumlah baris: " + totalCount);
            }

        } catch (Exception e) {
            logger.log(Level.SEVERE, "[EXCEPTION] Gagal mendapatkan data grid rekonsiliasi: " + e.getMessage(), e);
            vkode = 500;
            data = new ArrayList<>();
        }

        HttpStatusHelper.StatusInfo statusInfo = HttpStatusHelper.getInfo(vkode);

        Map<String, Object> jsonResponse = new HashMap<>();
        jsonResponse.put("draw", draw);
        jsonResponse.put("recordsTotal", totalCount);
        jsonResponse.put("recordsFiltered", totalCount);
        jsonResponse.put("data", data);
        jsonResponse.put("code", vkode);
        jsonResponse.put("code_Status", statusInfo.getCodeStatus());
        jsonResponse.put("code_message", statusInfo.getCodeMessage());

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        try (PrintWriter out = resp.getWriter()) {
            out.print(gson.toJson(jsonResponse));
        }
    }

    // 4. Handle Sinkronisasi: 1. Ambil dari DB Modiv & Insert ke MIV, 2. Baca dari MIV
    private void handleSyncAndRead(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String tanggalTrans = req.getParameter("tanggal");
        if (tanggalTrans == null || tanggalTrans.trim().isEmpty()) {
            tanggalTrans = "20260813";
        }

        List<String> pesanMsg = new ArrayList<>();
        int vkode = 200;

        try {
            boolean isSynced = serviceModiv.syncDataToMiv(tanggalTrans, "D", pesanMsg);

            if (!isSynced) {
                vkode = 500;
            } else {
                vkode = 200;
            }
        } catch (Exception e) {
            logger.log(Level.SEVERE, "[SYNC ERROR] " + e.getMessage(), e);
            vkode = 500;
            pesanMsg.add("500|Gagal sinkronisasi: " + e.getMessage());
        }

        HttpStatusHelper.StatusInfo statusInfo = HttpStatusHelper.getInfo(vkode);
        Map<String, Object> jsonResponse = new HashMap<>();
        jsonResponse.put("code", vkode);
        jsonResponse.put("code_Status", statusInfo.getCodeStatus());
        jsonResponse.put("code_message", !pesanMsg.isEmpty() ? pesanMsg.get(0) : statusInfo.getCodeMessage());

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        try (PrintWriter out = resp.getWriter()) {
            out.print(gson.toJson(jsonResponse));
        }
    }

    // 5. Handle Detail Data (Membaca dari MIV dengan pagination)
    private void handleGetDetailData(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int draw = 1;
        try {
            draw = Integer.parseInt(req.getParameter("draw"));
        } catch (NumberFormatException ignored) {}

        int startIndex = 0;
        int length = 10;
        try {
            startIndex = Integer.parseInt(req.getParameter("start"));
            length = Integer.parseInt(req.getParameter("length"));
        } catch (Exception ignored) {}

        int start = (startIndex / length) + 1;
        String tanggalTrans = req.getParameter("tanggal");

        int vkode = 200;
        int totalCount = 0;
        List<String> pesanMsg = new ArrayList<>();
        List<Map<String, Object>> data = new ArrayList<>();

        try {
            data = serviceModiv.getDetailDataModiv(start, length, tanggalTrans, "D", pesanMsg, new ArrayList<>());

            if (data == null) {
                vkode = 400;
                data = new ArrayList<>();
            } else {
                vkode = 200;
                totalCount = data.size(); 
            }
        } catch (Exception e) {
            logger.log(Level.SEVERE, "[DETAIL EXCEPTION] " + e.getMessage(), e);
            vkode = 500;
        }

        HttpStatusHelper.StatusInfo statusInfo = HttpStatusHelper.getInfo(vkode);

        Map<String, Object> jsonResponse = new HashMap<>();
        jsonResponse.put("draw", draw);
        jsonResponse.put("recordsTotal", totalCount);
        jsonResponse.put("recordsFiltered", totalCount);
        jsonResponse.put("data", data);
        jsonResponse.put("code", vkode);
        jsonResponse.put("code_Status", statusInfo.getCodeStatus());
        jsonResponse.put("code_message", statusInfo.getCodeMessage());

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        try (PrintWriter out = resp.getWriter()) {
            out.print(gson.toJson(jsonResponse));
        }
    }

    // 6. Handle Update Validasi (Menyimpan Status Checkbox & Keterangan)
    private void handleUpdateValidasi(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }

        JsonObject jsonBody = JsonParser.parseString(sb.toString()).getAsJsonObject();
        String keterangan = jsonBody.has("keterangan") && !jsonBody.get("keterangan").isJsonNull() 
                            ? jsonBody.get("keterangan").getAsString() : null;
                            
        JsonArray itemsArray = jsonBody.getAsJsonArray("items");
        List<Map<String, Object>> itemsList = new ArrayList<>();

        for (JsonElement el : itemsArray) {
            JsonObject obj = el.getAsJsonObject();
            Map<String, Object> map = new HashMap<>();
            map.put("no_va", obj.get("no_va").getAsString());
            map.put("tgl_trans", obj.get("tgl_trans").getAsString());
            map.put("kd_validasi", obj.get("kd_validasi").getAsInt());
            itemsList.add(map);
        }

        List<String> pesanMsg = new ArrayList<>();
        boolean success = serviceModiv.updateValidasiData(itemsList, keterangan, pesanMsg);

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        
        PrintWriter out = resp.getWriter();
        JsonObject jsonResponse = new JsonObject();
        jsonResponse.addProperty("status", success ? "success" : "error");
        jsonResponse.addProperty("code_message", pesanMsg.isEmpty() ? "" : pesanMsg.get(0));
        
        out.print(jsonResponse.toString());
        out.flush();
    }
}