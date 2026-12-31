package agendamento;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.Configura;
import clinica.TipoServico;
import java.util.Calendar;
import java.util.Date;
import java.util.Map;
import java.util.HashMap;

/**
 * Responsável pela persistência e gestão de agendamentos na base de dados.
 * Implementa validações de calendário para garantir a conformidade com o
 * período de funcionamento da clínica.
 */
public class AgendamentoDAO {

    /**
     * Recupera todos os agendamentos registados.
     * 
     * @return Lista de objetos Agendamento, ordenados por data decrescente.
     */
    public static List<Agendamento> getAll() {
        List<Agendamento> list = new ArrayList<>();
        String sql = "SELECT * FROM Agendamento ORDER BY DataHoraInicio DESC";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next())
                list.add(new Agendamento(rs));
        } catch (SQLException e) {
            System.err.println("Erro ao listar agendamentos: " + e.getMessage());
        }
        return list;
    }

    /**
     * Recupera todos os horários configurados no sistema.
     * 
     * @return Lista de horários disponíveis.
     */
    public static List<clinica.Horario> getAllHorarios() {
        List<clinica.Horario> list = new ArrayList<>();
        String sql = "SELECT h.*, c.Localidade FROM Horario h JOIN Clinica c ON h.Clinica_IDClinica = c.IDClinica ORDER BY c.Localidade, h.DiaSemana, h.HoraInicio";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                clinica.Horario h = new clinica.Horario(rs);
                h.setClinicaNome(rs.getString("Localidade"));
                list.add(h);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar horarios: " + e.getMessage());
        }
        return list;
    }

    /**
     * Armazena um agendamento, validando restrições de calendário. Se já tiver
     * identificador, a marcação existente é alterada (reagendamento).
     * 
     * @param a Objeto contendo os dados do agendamento.
     * @return Número de registos afetados ou -2 se a data for inválida.
     */
    public static int save(Agendamento a) {
        if (isWeekendOrHoliday(a.getDataHoraInicio())) {
            System.err.println("Erro: Data de agendamento coincide com período de encerramento.");
            return -2;
        }

        // Validação de Sobreposição (Overlap)
        // Assume duração padrão de 30 minutos se a DataHoraFim não estiver definida (o
        // que é comum antes de gravar)
        long durationMs = 30 * 60 * 1000;
        java.sql.Timestamp startNew = a.getDataHoraInicio();
        java.sql.Timestamp endNew = (a.getDataHoraFim() != null) ? a.getDataHoraFim()
                : new java.sql.Timestamp(startNew.getTime() + durationMs);

        if (checkAnimalOverlap(a, startNew, endNew)) {
            return -3; // Animal overlap
        }

        if (checkServiceOverlap(a, startNew, endNew)) {
            return -4; // Service overlap
        }

        boolean reagendar = a.getIdAgendamento() != null;
        String sql = reagendar
                ? "UPDATE Agendamento SET DataHoraInicio = ?, Motivo = ?, Cliente_NIF = ?, Animal_IDAnimal = ?, IDHorario = ?, Clinica_IDClinica = ?, TipoServico_IDServico = ? WHERE IDAgendamento = ? AND Status NOT IN ('Cancelado', 'Rejeitado')"
                : "INSERT INTO Agendamento (DataHoraInicio, Motivo, Cliente_NIF, Animal_IDAnimal, IDHorario, Clinica_IDClinica, TipoServico_IDServico) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setTimestamp(1, a.getDataHoraInicio());
            ps.setString(2, a.getMotivo());
            ps.setString(3, a.getClienteNif());

            if (a.getAnimalId() != null)
                ps.setInt(4, a.getAnimalId());
            else
                ps.setNull(4, java.sql.Types.INTEGER);

            ps.setInt(5, a.getHorarioId());
            ps.setInt(6, a.getClinicaId());
            ps.setInt(7, a.getTipoServicoId());
            if (reagendar)
                ps.setInt(8, a.getIdAgendamento());

            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Erro ao criar agendamento: " + e.getMessage());
        }
        return -1;
    }

    /**
     * Verifica se o Animal já tem agendamento no intervalo.
     */
    private static boolean checkAnimalOverlap(Agendamento a, java.sql.Timestamp start, java.sql.Timestamp end) {
        if (a.getAnimalId() == null)
            return false;
        String sql = "SELECT COUNT(*) FROM Agendamento " +
                "WHERE Animal_IDAnimal = ? " +
                "AND Status NOT IN ('Cancelado', 'Rejeitado') " +
                "AND (DataHoraInicio < ? AND DataHoraFim > ?) " +
                "AND IDAgendamento <> ?";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getAnimalId());
            ps.setTimestamp(2, end);
            ps.setTimestamp(3, start);
            ps.setInt(4, a.getIdAgendamento() != null ? a.getIdAgendamento() : 0);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("Erro checkAnimalOverlap: " + e.getMessage());
        }
        return false;
    }

    /**
     * Verifica se o Serviço já está ocupado nesta clínica no intervalo.
     */
    private static boolean checkServiceOverlap(Agendamento a, java.sql.Timestamp start, java.sql.Timestamp end) {
        String sql = "SELECT COUNT(*) FROM Agendamento " +
                "WHERE TipoServico_IDServico = ? AND Clinica_IDClinica = ? " +
                "AND Status NOT IN ('Cancelado', 'Rejeitado') " +
                "AND (DataHoraInicio < ? AND DataHoraFim > ?) " +
                "AND IDAgendamento <> ?";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getTipoServicoId());
            ps.setInt(2, a.getClinicaId());
            ps.setTimestamp(3, end);
            ps.setTimestamp(4, start);
            ps.setInt(5, a.getIdAgendamento() != null ? a.getIdAgendamento() : 0);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("Erro checkServiceOverlap: " + e.getMessage());
        }
        return false;
    }

    /**
     * Recupera a lista de tipos de serviço disponíveis.
     * 
     * @return Lista de serviços.
     */
    public static List<TipoServico> getTiposServico() {
        List<TipoServico> tipos = new ArrayList<>();
        String sql = "SELECT * FROM TipoServico";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next())
                tipos.add(new TipoServico(rs));
        } catch (SQLException e) {
            System.err.println("Erro ao listar tipos servico: " + e.getMessage());
        }
        return tipos;
    }

    /**
     * Recupera os agendamentos associados a um veterinário específico.
     * Realiza a junção entre agendamentos e escalas de serviço.
     * 
     * @param nLicenca Número da licença profissional do veterinário.
     * @return Lista de agendamentos filtrados.
     */
    public static List<Agendamento> getByVeterinario(String nLicenca) {
        List<Agendamento> list = new ArrayList<>();
        String sql = "SELECT a.* FROM Agendamento a " +
                "JOIN Escalonamento e ON a.IDHorario = e.IDHorario AND a.TipoServico_IDServico = e.IDServico " +
                "WHERE e.NLicenca = ? " +
                "ORDER BY a.DataHoraInicio ASC";

        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nLicenca);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(new Agendamento(rs));
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar agendamentos por veterinario: " + e.getMessage());
        }
        return list;
    }

    /**
     * Altera o estado de um agendamento.
     * 
     * @param id     Identificador do agendamento.
     * @param status Novo estado a aplicar.
     * @return Número de registos atualizados.
     */
    public static int updateStatus(int id, String status) {
        String sql = "UPDATE Agendamento SET Status = ? WHERE IDAgendamento = ?";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Erro ao atualizar status agendamento: " + e.getMessage());
        }
        return -1;
    }

    /**
     * Obtém um agendamento através do seu identificador.
     * 
     * @param id Identificador único do agendamento.
     * @return Objeto Agendamento correspondente ou nulo se não existir.
     */
    public static Agendamento getById(int id) {
        String sql = "SELECT * FROM Agendamento WHERE IDAgendamento = ?";
        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return new Agendamento(rs);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao ler agendamento por ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Verifica se uma data corresponde a um fim de semana ou feriado nacional.
     * 
     * @param date Data a ser validada.
     * @return Verdadeiro se a data coincidir com um período de encerramento.
     */
    public static boolean isWeekendOrHoliday(Date date) {
        if (date == null)
            return false;
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);

        int dayOfWeek = cal.get(Calendar.DAY_OF_WEEK);
        if (dayOfWeek == Calendar.SATURDAY || dayOfWeek == Calendar.SUNDAY)
            return true;

        int month = cal.get(Calendar.MONTH);
        int day = cal.get(Calendar.DAY_OF_MONTH);

        if (month == Calendar.JANUARY && day == 1)
            return true; // Ano Novo
        if (month == Calendar.APRIL && day == 25)
            return true; // Dia da Liberdade
        if (month == Calendar.MAY && day == 1)
            return true; // Dia do Trabalhador
        if (month == Calendar.JUNE && day == 10)
            return true; // Dia de Portugal
        if (month == Calendar.AUGUST && day == 15)
            return true; // Assunção de Nossa Senhora
        if (month == Calendar.OCTOBER && day == 5)
            return true; // Implantação da República
        if (month == Calendar.NOVEMBER && day == 1)
            return true; // Todos os Santos
        if (month == Calendar.DECEMBER && day == 1)
            return true; // Restauração da Independência
        if (month == Calendar.DECEMBER && day == 8)
            return true; // Imaculada Conceição
        if (month == Calendar.DECEMBER && day == 25)
            return true; // Natal

        // Feriados móveis, calculados a partir da Páscoa
        java.time.LocalDate dia = java.time.LocalDate.of(cal.get(Calendar.YEAR), month + 1, day);
        java.time.LocalDate pascoa = getPascoa(dia.getYear());

        return dia.equals(pascoa.minusDays(2)) // Sexta-feira Santa
                || dia.equals(pascoa.plusDays(60)); // Corpo de Deus
    }

    /**
     * Calcula o domingo de Páscoa (algoritmo de Meeus para o calendário gregoriano).
     * 
     * @param ano Ano pretendido.
     * @return Data do domingo de Páscoa.
     */
    static java.time.LocalDate getPascoa(int ano) {
        int a = ano % 19;
        int b = ano / 100;
        int c = ano % 100;
        int d = (19 * a + b - b / 4 - (b - (b + 8) / 25 + 1) / 3 + 15) % 30;
        int e = (32 + 2 * (b % 4) + 2 * (c / 4) - d - c % 4) % 7;
        int f = d + e - 7 * ((a + 11 * d + 22 * e) / 451) + 114;

        return java.time.LocalDate.of(ano, f / 31, f % 31 + 1);
    }

    /**
     * Recupera agendamentos futuros confirmados para um animal.
     * 
     * @param animalId Identificador do animal.
     * @return Lista de mapas com dados do agendamento (Data, Motivo, Serviço).
     */
    public static List<Map<String, Object>> getFutureAppointments(int animalId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT a.DataHoraInicio, a.Motivo, ts.Nome as Servico " +
                "FROM Agendamento a " +
                "JOIN TipoServico ts ON a.TipoServico_IDServico = ts.IDServico " +
                "WHERE a.Animal_IDAnimal = ? " +
                "AND a.DataHoraInicio > NOW() " +
                "AND a.Status NOT IN ('Cancelado', 'Rejeitado') " +
                "ORDER BY a.DataHoraInicio ASC";

        try (Connection con = new Configura().getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, animalId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("DataHora", rs.getTimestamp("DataHoraInicio"));
                    map.put("Motivo", rs.getString("Motivo"));
                    map.put("Servico", rs.getString("Servico"));
                    list.add(map);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar agendamentos futuros: " + e.getMessage());
        }
        return list;
    }
}
