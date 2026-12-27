package com.ctfprank;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Lightweight health check endpoint for cloud hosting platforms (Render, Railway).
 * Does not expose credentials, database hostnames, or participant submissions.
 */
@WebServlet("/api/health")
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setStatus(HttpServletResponse.SC_OK);
        resp.getWriter().write("{"
                + "\"status\":\"ok\","
                + "\"dbConfigured\":" + Database.isConfigured() + ","
                + "\"adminConfigured\":" + AdminAuthServlet.isAdminConfigured()
                + "}");
    }
}
