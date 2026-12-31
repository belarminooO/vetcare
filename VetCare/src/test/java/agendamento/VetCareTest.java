package agendamento;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

import util.Html;

/**
 * Testes das regras que não precisam da base de dados.
 */
public class VetCareTest {

    public static void main(String[] args) {
        verificar(AgendamentoDAO.getPascoa(2024).equals(LocalDate.of(2024, 3, 31)), "Páscoa de 2024");
        verificar(AgendamentoDAO.getPascoa(2025).equals(LocalDate.of(2025, 4, 20)), "Páscoa de 2025");
        verificar(AgendamentoDAO.getPascoa(2026).equals(LocalDate.of(2026, 4, 5)), "Páscoa de 2026");

        verificar(fechado("2026-04-03T10:00"), "Sexta-feira Santa");
        verificar(fechado("2026-06-04T10:00"), "Corpo de Deus");
        verificar(fechado("2026-12-25T10:00"), "Natal");
        verificar(fechado("2026-01-10T10:00"), "sábado");
        verificar(fechado("2026-01-11T10:00"), "domingo");
        verificar(!fechado("2026-01-12T10:00"), "segunda-feira normal");
        verificar(!AgendamentoDAO.isWeekendOrHoliday(null), "data em falta");

        // Uma marcação num dia de encerramento é recusada antes de chegar à base de dados
        Agendamento a = new Agendamento();
        a.setDataHoraInicio(Timestamp.valueOf(LocalDateTime.parse("2026-04-03T10:00")));
        verificar(AgendamentoDAO.save(a) == -2, "marcação recusada em feriado");

        verificar(Html.escape("<script>alert('x')</script>")
                .equals("&lt;script&gt;alert(&#39;x&#39;)&lt;/script&gt;"), "HTML escapado");
        verificar(Html.escape("Tosse & febre").equals("Tosse &amp; febre"), "& escapado");
        verificar(Html.escape(12).equals("12"), "números");

        verificar(Html.dataHora(Timestamp.valueOf("2026-12-31 09:30:00")).equals("31/12/2026 09:30"), "data formatada");
        verificar(Html.dataHora(null).equals("-"), "data vazia");

        System.out.println("Todos os testes passaram");
    }

    private static boolean fechado(String data) {
        return AgendamentoDAO.isWeekendOrHoliday(Timestamp.valueOf(LocalDateTime.parse(data)));
    }

    private static void verificar(boolean condicao, String nome) {
        if (!condicao) {
            throw new AssertionError(nome);
        }
        System.out.println("ok - " + nome);
    }
}
