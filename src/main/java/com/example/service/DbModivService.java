package com.example.service;

import oracle.jdbc.pool.OracleDataSource;

import javax.sql.DataSource;
import java.io.InputStream;
import java.sql.Connection;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DbModivService {
    private static final Logger logger = Logger.getLogger(DbModivService.class.getName());
    private DataSource dataSource;

    public DbModivService() throws Exception {
        this.dataSource = initDataSource();
    }

    private DataSource initDataSource() throws Exception {
        Properties props = new Properties();

        // Membaca file db.properties yang sama
        try (InputStream input = getClass().getClassLoader().getResourceAsStream("db.properties")) {
            if (input == null) {
                throw new Exception("File db.properties tidak ditemukan di classpath.");
            }
            props.load(input);
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Gagal membaca file db.properties", e);
            throw e;
        }

        OracleDataSource ods = new OracleDataSource();
        // Mengambil konfigurasi khusus db_modiv dari db.properties
        ods.setURL(props.getProperty("db.modiv.url"));
        ods.setUser(props.getProperty("db.modiv.user"));
        ods.setPassword(props.getProperty("db.modiv.password"));

        // ====== OPTIMASI KONEKSI ======
        Properties connProps = new Properties();
        connProps.setProperty("oracle.jdbc.fanEnabled", "false");
        connProps.setProperty("oracle.net.CONNECT_TIMEOUT", "10000");
        connProps.setProperty("oracle.net.READ_TIMEOUT", "30000");
        ods.setConnectionProperties(connProps);

        ods.setImplicitCachingEnabled(true);
        ods.setFastConnectionFailoverEnabled(false);

        return ods;
    }

    public Connection getConnection() throws Exception {
        return dataSource.getConnection();
    }

    public boolean testConnection() {
        try (Connection conn = getConnection()) {
            logger.info("Koneksi ke db_modiv berhasil!");
            return true;
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Gagal koneksi ke db_modiv", e);
            return false;
        }
    }

    public DataSource getDataSource() {
        return this.dataSource;
    }
}