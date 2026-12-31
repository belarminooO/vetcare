package util;

/**
 * Prepara texto para ser mostrado nas páginas JSP.
 */
public class Html {

    /**
     * Substitui os caracteres especiais do HTML, para que os dados escritos
     * pelos utilizadores nunca sejam interpretados como código da página.
     *
     * @param value Valor a mostrar.
     * @return Texto seguro para incluir no HTML.
     */
    public static String escape(Object value) {
        return String.valueOf(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    /**
     * Mostra uma data e hora no formato português (31/12/2026 09:30).
     *
     * @param value Timestamp ou LocalDateTime.
     * @return Data formatada ou "-" se não existir.
     */
    public static String dataHora(Object value) {
        if (value instanceof java.sql.Timestamp) {
            value = ((java.sql.Timestamp) value).toLocalDateTime();
        }
        if (value instanceof java.time.LocalDateTime) {
            return ((java.time.LocalDateTime) value)
                    .format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
        }
        return value == null ? "-" : escape(value);
    }
}
