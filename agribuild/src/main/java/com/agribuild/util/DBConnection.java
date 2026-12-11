package com.agribuild.util;

import java.sql.Connection;
import java.sql.SQLException;
import jakarta.servlet.ServletContext;
import org.apache.commons.dbcp2.BasicDataSource;

/**
 * Connection pool using Apache DBCP2.
 * Connections are reused — no cold-connect delay per request.
 */
public class DBConnection {

    private static BasicDataSource dataSource;

    public static synchronized void init(ServletContext ctx) {
        if (dataSource != null) return; // already initialised

        String url      = ctx.getInitParameter("db.url");
        String user     = ctx.getInitParameter("db.user");
        String password = ctx.getInitParameter("db.password");

        dataSource = new BasicDataSource();
        dataSource.setDriverClassName("oracle.jdbc.driver.OracleDriver");
        dataSource.setUrl(url);
        dataSource.setUsername(user);
        dataSource.setPassword(password);

        // Pool settings
        dataSource.setInitialSize(3);          // open 3 connections at startup
        dataSource.setMaxTotal(10);            // max 10 simultaneous connections
        dataSource.setMinIdle(2);              // keep at least 2 idle
        dataSource.setMaxIdle(5);
        dataSource.setMaxWaitMillis(5000);     // wait up to 5s for a free connection
        dataSource.setValidationQuery("SELECT 1 FROM DUAL");
        dataSource.setTestOnBorrow(true);      // validate before handing out
        dataSource.setTestWhileIdle(true);
        dataSource.setTimeBetweenEvictionRunsMillis(30000);
    }

    public static Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("DataSource not initialised. Call DBConnection.init() first.");
        }
        return dataSource.getConnection();
    }
}
