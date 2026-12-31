<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
    Lista de agendamentos do sistema.
    Apresenta as marcações com indicação visual de estado (Pendente, Confirmado, Cancelado).
    Permite ações de gestão dependendo do estado do agendamento.
--%>
<%@ page import="java.util.List" %>
<%@ page import="agendamento.*" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>VetCare - Agendamentos</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <div class="header">
        <div class="container">
            <h1>VetCare Manager</h1>
            <nav>
                <a href="${pageContext.request.contextPath}/" class="nav-link">Home</a>
                <a href="${pageContext.request.contextPath}/vets" class="nav-link">Veterinários</a>
                <a href="${pageContext.request.contextPath}/clientes" class="nav-link">Clientes</a>
                <a href="${pageContext.request.contextPath}/animais" class="nav-link">Animais</a>
                <a href="${pageContext.request.contextPath}/agendamentos" class="nav-link">Agendamentos</a>
                <a href="${pageContext.request.contextPath}/manager" class="nav-link">Gestão</a>
            </nav>
        </div>
    </div>

    <div class="container">
        <div class="card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                <h2>Agendamentos</h2>
                <a href="agendamentos?p=new" class="btn btn-primary">+ Novo Agendamento</a>
            </div>

            <% if ("invalid_tutor".equals(request.getParameter("error"))) { %>
                <div class="alert alert-danger">
                    <strong>Erro:</strong> O animal selecionado não pertence ao tutor escolhido.
                </div>
            <% } %>

            <table>
                <thead>
                    <tr>
                        <th>Data/Hora</th>
                        <th>Motivo</th>
                        <th>Animal (ID)</th>
                        <th>Cliente</th>
                        <th>Estado</th>
                        <th>Ações</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                    // DATA BINDING: Recupera a lista de objetos do domínio enviados pelo Controlador (Servlet)
                    List<Agendamento> lista = (List<Agendamento>) request.getAttribute("listaAgendamentos");
                    if (lista != null) {
                        for (Agendamento a : lista) {
                    %>
                    <tr>
                        <td><%= util.Html.dataHora(a.getDataHoraInicio()) %></td>
                        <td><%= util.Html.escape(a.getMotivo()) %></td>
                        <td><%= util.Html.escape((a.getAnimalId() != null ? a.getAnimalId() : "-")) %></td>
                        <td><%= util.Html.escape(a.getClienteNif()) %></td>
                        <td><span class="badge"><%= util.Html.escape((a.getStatus()!=null?a.getStatus():"Agendado")) %></span></td>
                        <td>
                            <% if (!"Cancelado".equals(a.getStatus()) && !"Rejeitado".equals(a.getStatus())) { %>
                                <form action="agendamentos" method="post" style="display: inline;" onsubmit="return confirm('Confirmar cancelamento?')">
                                    <input type="hidden" name="p" value="cancel">
                                    <input type="hidden" name="id" value="<%= util.Html.escape(a.getIdAgendamento()) %>">
                                    <button type="submit" class="btn btn-sm btn-danger">Cancelar</button>
                                </form>
                                <form action="agendamentos" method="post" style="display: inline;" onsubmit="return confirm('Confirmar rejeição?')">
                                    <input type="hidden" name="p" value="reject">
                                    <input type="hidden" name="id" value="<%= util.Html.escape(a.getIdAgendamento()) %>">
                                    <button type="submit" class="btn btn-sm btn-secondary">Rejeitar</button>
                                </form>
                                <a href="agendamentos?p=resched&id=<%= util.Html.escape(a.getIdAgendamento()) %>" class="btn btn-sm">Reagendar</a>
                            <% } %>
                        </td>
                    </tr>
                    <%
                        }
                    } else {
                    %>
                    <tr><td colspan="6">Sem agendamentos.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>
