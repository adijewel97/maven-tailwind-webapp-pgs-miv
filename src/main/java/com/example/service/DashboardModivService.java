package com.example.service;

import com.example.utils.LoggerUtil;

import javax.sql.DataSource;
import java.sql.*;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DashboardModivService {
    private static final Logger logger = LoggerUtil.getLogger(DashboardModivService.class);
    private final DataSource dataSourceMiv;   // Untuk database MIV (10.70.1.6)
    private final DataSource dataSourceModiv; // Untuk database Modiv (10.14.158.1)

    // Konstruktor menerima 2 DataSource berbeda
    public DashboardModivService(DataSource dataSourceMiv, DataSource dataSourceModiv) {
        this.dataSourceMiv = dataSourceMiv;
        this.dataSourceModiv = dataSourceModiv;
    }

    // 1. Membaca data utama melalui Stored Procedure Package Oracle (Menggantikan query langsung ke tabel MIV)
    // Mengambil data grid rekonsiliasi melalui Stored Procedure Package Oracle
    public List<Map<String, Object>> getMonlapRekonFlagGrid(String vblnUsulan, String vtglFlag, 
                                                            List<String> pesanMsg, List<Boolean> statusMsg) {
        List<Map<String, Object>> resultList = new ArrayList<>();
        
        // Sintaks pemanggilan Stored Procedure package (2 parameter IN, 1 OUT RefCursor, 1 OUT VARCHAR2)
        String callSql = "{ call OPHARTDE.VER_MON_LAP.monlap_rkp_rekonflag_p2apst_vs_modiv_perva(?, ?, ?, ?) }";

        try (Connection conn = dataSourceMiv.getConnection();
             CallableStatement cstmt = conn.prepareCall(callSql)) {

            // Set parameter IN
            cstmt.setString(1, vblnUsulan);
            cstmt.setString(2, vtglFlag);

            // Register parameter OUT untuk RefCursor dan Pesan
            cstmt.registerOutParameter(3, oracle.jdbc.OracleTypes.CURSOR);
            cstmt.registerOutParameter(4, java.sql.Types.VARCHAR);

            // Eksekusi Stored Procedure
            cstmt.execute();

            String pesanOutput = cstmt.getString(4);

            // Ambil data dari cursor (parameter ke-3)
            try (ResultSet rs = (ResultSet) cstmt.getObject(3)) {
                if (rs != null) {
                    ResultSetMetaData metaData = rs.getMetaData();
                    int columnCount = metaData.getColumnCount();

                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        for (int i = 1; i <= columnCount; i++) {
                            row.put(metaData.getColumnLabel(i), rs.getObject(i));
                        }
                        resultList.add(row);
                    }
                }
            }

            statusMsg.add(true);
            pesanMsg.add("200|Berhasil mengambil data grid rekonsiliasi. " + (pesanOutput != null ? pesanOutput : ""));

        } catch (SQLException e) {
            logger.log(Level.SEVERE, "SQL Error pada getMonlapRekonFlagGrid: " + e.getMessage(), e);
            statusMsg.add(false);
            pesanMsg.add("500|Database Error: " + e.getMessage());
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Error umum pada getMonlapRekonFlagGrid: " + e.getMessage(), e);
            statusMsg.add(false);
            pesanMsg.add("500|Internal Server Error: " + e.getMessage());
        }

        return resultList;
    }

    // 2. Mengambil data detail dengan pagination dari MIV (10.70.1.6)
    public List<Map<String, Object>> getDetailDataModiv(int start, int length, String tanggalTrans, String jenis,
                                                        List<String> pesanMsg, List<Boolean> statusMsg) {
        List<Map<String, Object>> resultList = new ArrayList<>();
        String sql = "SELECT * FROM ( " +
                     "  SELECT a.*, ROWNUM rnum FROM ( " +
                     "    SELECT * FROM OPHARTDE.VER_VA_BANK_MIV_FLAG_DEBET WHERE TANGGAL_TRANS = ? AND JENIS = ? " +
                     "  ) a WHERE ROWNUM <= ? " +
                     ") WHERE rnum >= ?";

        int endRow = start + length - 1;

        try (Connection conn = dataSourceMiv.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tanggalTrans);
            ps.setString(2, jenis);
            ps.setInt(3, endRow);
            ps.setInt(4, start);

            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();

                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    for (int i = 1; i <= columnCount; i++) {
                        String colName = metaData.getColumnName(i);
                        if (!"RNUM".equalsIgnoreCase(colName)) {
                            row.put(colName, rs.getObject(i));
                        }
                    }
                    resultList.add(row);
                }
            }

            statusMsg.add(true);
            pesanMsg.add("200|Berhasil mengambil data detail dari VER_VA_BANK_MIV_FLAG_DEBET");

        } catch (Exception e) {
            logger.log(Level.SEVERE, "SQL Error pada getDetailDataModiv: " + e.getMessage(), e);
            statusMsg.add(false);
            pesanMsg.add("500|Database Error: " + e.getMessage());
        } 
        return resultList;
    }

    // 3. SINKRONISASI LINTAS DATABASE (Hapus data lama tanggal tersebut di MIV, lalu Insert ulang dari Modiv)
    public boolean syncDataToMiv(String tanggalTrans, String jenis, List<String> pesanMsg) {
        String deleteSql = "DELETE FROM OPHARTDE.VER_VA_BANK_MIV_FLAG_DEBET_TEMP WHERE TANGGAL_TRANS = ? AND JENIS = ?";
        
        String selectSql = "WITH RankedData AS (" +
                            "    SELECT TANGGAL, TANGGAL_TRANS, KODE_BANK, CORPORATE, REF_NUMBER, SEQ_NUMBER, " +
                            "           NO_ACCOUNT, NO_VA, JENIS, CURRENCY, NOMINAL, KETERANGAN, CREATE_DATE, " +
                            "           CREDIT, DEBIT, FLAG, NO_URUT, STATUS, " +
                            "           ROW_NUMBER() OVER (" +
                            "               PARTITION BY TANGGAL, TANGGAL_TRANS, KODE_BANK, CORPORATE, REF_NUMBER, SEQ_NUMBER, NO_ACCOUNT, NO_VA, JENIS " +
                            "               ORDER BY CREATE_DATE DESC" +
                            "           ) as rn " +
                            "    FROM DASHBOARD.VINSVERTIKAL_INT_P2APST_V2 " +
                            "    WHERE TANGGAL_TRANS = ? AND JENIS = ? " +
                            ") " +
                            "SELECT TANGGAL, TANGGAL_TRANS, KODE_BANK, CORPORATE, REF_NUMBER, SEQ_NUMBER, " +
                            "       NO_ACCOUNT, NO_VA, JENIS, CURRENCY, NOMINAL, KETERANGAN, CREATE_DATE, " +
                            "       CREDIT, DEBIT, FLAG, NO_URUT, STATUS " +
                            "FROM RankedData " +
                            "WHERE rn = 1 " +
                            "  AND STATUS = 'VALID'";

        String insertSql = "INSERT INTO OPHARTDE.VER_VA_BANK_MIV_FLAG_DEBET_TEMP " +
                           "(TANGGAL, TANGGAL_TRANS, KODE_BANK, CORPORATE, REF_NUMBER, SEQ_NUMBER, " +
                           "NO_ACCOUNT, NO_VA, JENIS, CURRENCY, NOMINAL, KETERANGAN, CREATE_DATE, " +
                           "CREDIT, DEBIT, FLAG, NO_URUT, STATUS, TGLINSERT) " +
                           "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATE)";

        try (Connection connModiv = dataSourceModiv.getConnection();
             Connection connMiv = dataSourceMiv.getConnection();
             PreparedStatement psSelect = connModiv.prepareStatement(selectSql)) {

            connMiv.setAutoCommit(false);

            try {
                // LANGKAH 1: Bersihkan/Hapus data lama di MIV untuk tanggal & jenis yang sama agar tidak duplikat
                try (PreparedStatement psDelete = connMiv.prepareStatement(deleteSql)) {
                    psDelete.setString(1, tanggalTrans);
                    psDelete.setString(2, jenis);
                    psDelete.executeUpdate();
                }

                // LANGKAH 2: Ambil data terbaru dari DB Modiv
                psSelect.setString(1, tanggalTrans);
                psSelect.setString(2, jenis);

                int count = 0;
                try (ResultSet rs = psSelect.executeQuery();
                     PreparedStatement psInsert = connMiv.prepareStatement(insertSql)) {
                    
                    while (rs.next()) {
                        psInsert.setTimestamp(1, rs.getTimestamp("TANGGAL"));
                        psInsert.setString(2, rs.getString("TANGGAL_TRANS"));
                        psInsert.setString(3, rs.getString("KODE_BANK"));
                        psInsert.setString(4, rs.getString("CORPORATE"));
                        psInsert.setString(5, rs.getString("REF_NUMBER"));
                        psInsert.setString(6, rs.getString("SEQ_NUMBER"));
                        psInsert.setString(7, rs.getString("NO_ACCOUNT"));
                        psInsert.setString(8, rs.getString("NO_VA"));
                        psInsert.setString(9, rs.getString("JENIS"));
                        psInsert.setString(10, rs.getString("CURRENCY"));
                        psInsert.setString(11, rs.getString("NOMINAL"));
                        psInsert.setString(12, rs.getString("KETERANGAN"));
                        // Perbaikan untuk CREATE_DATE (gunakan setTimestamp agar aman dari format error)
                        psInsert.setTimestamp(13, rs.getTimestamp("CREATE_DATE"));
                        psInsert.setString(14, rs.getString("CREDIT"));
                        psInsert.setString(15, rs.getString("DEBIT"));
                        psInsert.setString(16, rs.getString("FLAG"));
                        psInsert.setString(17, rs.getString("NO_URUT"));
                        psInsert.setString(18, rs.getString("STATUS"));

                        psInsert.addBatch();
                        count++;

                        if (count % 1000 == 0) {
                            psInsert.executeBatch();
                        }
                    }
                    psInsert.executeBatch();
                }

                // Commit transaksi jika semua proses sukses
                connMiv.commit();
                pesanMsg.add("200|Sinkronisasi berhasil. Total data diperbarui di MIV: " + count + " baris.");
                return true;

            } catch (SQLException ex) {
                connMiv.rollback();
                throw ex;
            }

        } catch (SQLException e) {
            logger.log(Level.SEVERE, "SQL Error saat sync lintas database: " + e.getMessage(), e);
            pesanMsg.add("500|Database Error saat Sync: " + e.getMessage());
            return false;
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Error umum saat sync lintas database: " + e.getMessage(), e);
            pesanMsg.add("500|Internal Server Error saat Sync: " + e.getMessage());
            return false;
        }
    }

    // 4. UPDATE VALIDASI & KETERANGAN (Untuk update status KD_VALIDASI dan KET_VALIDASI berdasarkan NO_VA & TGL_TRANS)
    public boolean updateValidasiData(List<Map<String, Object>> items, String keterangan, List<String> pesanMsg) {
        String updateSql = "UPDATE OPHARTDE.VER_VA_BANK_MIV_FLAG_DEBET " +
                           "SET KD_VALIDASI = ?, TGL_VALIDASI = SYSDATE, KET_VALIDASI = ? " +
                           "WHERE NO_VA = ? AND TGL_TRANS = ?";

        try (Connection conn = dataSourceMiv.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(updateSql)) {

            conn.setAutoCommit(false);

            for (Map<String, Object> item : items) {
                int kdValidasi = Integer.parseInt(String.valueOf(item.get("kd_validasi")));
                String noVa = String.valueOf(item.get("no_va"));
                String tglTrans = String.valueOf(item.get("tgl_trans"));

                pstmt.setInt(1, kdValidasi);
                
                // Jika KD_VALIDASI = 0 (tidak valid), isi keterangan dari parameter. Jika 1, set null.
                if (kdValidasi == 0) {
                    pstmt.setString(2, keterangan);
                } else {
                    pstmt.setNull(2, java.sql.Types.VARCHAR);
                }

                pstmt.setString(3, noVa);
                pstmt.setString(4, tglTrans);
                
                pstmt.addBatch();
            }

            pstmt.executeBatch();
            conn.commit();
            pesanMsg.add("200|Validasi data berhasil disimpan.");
            return true;

        } catch (SQLException e) {
            logger.log(Level.SEVERE, "SQL Error saat updateValidasiData: " + e.getMessage(), e);
            pesanMsg.add("500|Database Error saat Update Validasi: " + e.getMessage());
            return false;
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Error umum saat updateValidasiData: " + e.getMessage(), e);
            pesanMsg.add("500|Internal Server Error saat Update Validasi: " + e.getMessage());
            return false;
        }
    }
}