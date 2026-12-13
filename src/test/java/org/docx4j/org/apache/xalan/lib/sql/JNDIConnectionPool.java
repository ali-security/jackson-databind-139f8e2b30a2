package org.docx4j.org.apache.xalan.lib.sql;

// Made-up test class (same name as embedded Xalan gadget) that should
// trigger checks for [databind#3003]
public class JNDIConnectionPool {
    public JNDIConnectionPool(String s) {
        throw new Error("Wrong!");
    }
}
