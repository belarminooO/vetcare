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
}
