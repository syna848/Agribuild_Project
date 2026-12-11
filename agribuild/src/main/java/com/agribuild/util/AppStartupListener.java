package com.agribuild.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Initialises the DB connection pool when Tomcat starts the app.
 * This means the first user request is fast — no cold-connect wait.
 */
@WebListener
public class AppStartupListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        DBConnection.init(sce.getServletContext());
        System.out.println("[AgriBuild] DB connection pool initialised.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[AgriBuild] App shutting down.");
    }
}
