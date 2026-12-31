-- Dados inventados, apenas para experimentar a aplicação.

SET NAMES utf8mb4;
USE VetCare;

INSERT INTO TipoServico (IDServico, Nome) VALUES
    (1, 'Consulta'),
    (2, 'Vacinação'),
    (3, 'Cirurgia'),
    (4, 'Exame Físico'),
    (5, 'Resultado de Exame'),
    (6, 'Desparasitação'),
    (7, 'Tratamento Terapêutico');

INSERT INTO Clinica (IDClinica, Localidade, MoradaCompleta, CoordenadasGeograficas) VALUES
    (1, 'Lisboa', 'Rua do Exemplo 10, Lisboa', '38.7223, -9.1393'),
    (2, 'Setúbal', 'Avenida do Exemplo 25, Setúbal', '38.5244, -8.8882');

INSERT INTO Horario (DiaSemana, HoraInicio, HoraFim, Clinica_IDClinica)
SELECT d.Dia, t.Inicio, t.Fim, c.IDClinica
FROM Clinica c
CROSS JOIN (
    SELECT 1 AS Ordem, 'Segunda' AS Dia
    UNION ALL SELECT 2, 'Terca'
    UNION ALL SELECT 3, 'Quarta'
    UNION ALL SELECT 4, 'Quinta'
    UNION ALL SELECT 5, 'Sexta'
) d
CROSS JOIN (
    SELECT '09:00' AS Inicio, '13:00' AS Fim
    UNION ALL SELECT '14:00', '18:00'
) t
ORDER BY c.IDClinica, d.Ordem, t.Inicio;

INSERT INTO Veterinario (NLicenca, Nome) VALUES
    ('VET-001', 'Marta Exemplo'),
    ('VET-002', 'Rui Exemplo'),
    ('VET-003', 'Sofia Exemplo');

INSERT INTO Escalonamento (IDHorario, IDServico, NLicenca) VALUES
    (1, 1, 'VET-001'),
    (2, 2, 'VET-001'),
    (3, 3, 'VET-002'),
    (5, 1, 'VET-001'),
    (7, 4, 'VET-002'),
    (9, 2, 'VET-002'),
    (11, 1, 'VET-003'),
    (13, 6, 'VET-003');

INSERT INTO Cliente (NIF, NomeCompleto, Contactos, Morada, Distrito, Concelho, Freguesia, PreferenciasLinguisticas, TipoCliente) VALUES
    ('111222333', 'Ana Exemplo', 'ana@example.com', 'Rua das Flores 1', 'Lisboa', 'Lisboa', 'Alvalade', 'Português', 'Pessoa'),
    ('222333444', 'Bruno Exemplo', 'bruno@example.com', 'Rua do Sol 2', 'Setúbal', 'Setúbal', 'São Sebastião', 'Português', 'Pessoa'),
    ('555666777', 'Carla Exemplo', 'carla@example.com', 'Rua da Lua 3', 'Lisboa', 'Sintra', 'Queluz', 'Inglês', 'Pessoa'),
    ('999888777', 'Quinta do Exemplo, Lda.', 'quinta@example.com', 'Estrada Nova 4', 'Santarém', 'Tomar', 'Asseiceira', 'Português', 'Empresa');

INSERT INTO ClientePessoa (NIF) VALUES ('111222333'), ('222333444'), ('555666777');
INSERT INTO ClienteEmpresa (NIF, CapitalSocial) VALUES ('999888777', 50000.00);

INSERT INTO Catalogo (NomeComum, NomeCientifico, RegimeAlimentar, ExpectativaVida, PesoAdulto, ComprimentoAdulto, Porte) VALUES
    ('Cão', 'Canis lupus familiaris', 'Omnívoro', 13, 35.00, 90.00, 'Médio'),
    ('Gato', 'Felis catus', 'Carnívoro', 15, 5.00, 46.00, 'Pequeno'),
    ('Coelho', 'Oryctolagus cuniculus', 'Herbívoro', 9, 2.50, 40.00, 'Pequeno');

INSERT INTO Animal (IDAnimal, Nome, Raca, Sexo, DataNascimento, Filiacao, EstadoReprodutivo, Alergias, Cores, PesoAtual, CaracteristicasDistintivas, NumeroTransponder, Cliente_NIF, Catalogo_NomeComum) VALUES
    (1, 'Bolota', 'Labrador', 'F', CURDATE() - INTERVAL 4 YEAR, 'Thor e Nina', 'Esterilizado', 'Frango', 'Amarelo', 29.50, 'Mancha branca no peito', '900000000000001', '111222333', 'Cão'),
    (2, 'Mika', 'Europeu Comum', 'F', CURDATE() - INTERVAL 17 YEAR, NULL, 'Esterilizado', NULL, 'Cinzento', 4.20, 'Olhos verdes', '900000000000002', '111222333', 'Gato'),
    (3, 'Tobias', 'Beagle', 'M', CURDATE() - INTERVAL 7 YEAR, 'Rufus e Lola', 'Castrado', NULL, 'Tricolor', 38.00, NULL, '900000000000003', '222333444', 'Cão'),
    (4, 'Pipoca', 'Anão', 'F', CURDATE() - INTERVAL 2 YEAR, NULL, 'Intacto', NULL, 'Branco', 1.80, 'Orelha dobrada', NULL, '555666777', 'Coelho'),
    (5, 'Faísca', 'Pastor Alemão', 'M', CURDATE() - INTERVAL 5 YEAR, 'Max e Luna', 'Intacto', 'Pólen', 'Preto e castanho', 33.00, NULL, '900000000000005', '999888777', 'Cão');

-- As marcações ficam sempre na semana seguinte (segunda-feira = dia 0)
SET @segunda = CURDATE() + INTERVAL (7 - WEEKDAY(CURDATE())) DAY;

INSERT INTO Agendamento (DataHoraInicio, Motivo, Status, Custo, Cliente_NIF, Animal_IDAnimal, IDHorario, Clinica_IDClinica, TipoServico_IDServico) VALUES
    (TIMESTAMP(@segunda, '10:00'), 'Consulta anual', 'Agendado', 35.00, '111222333', 1, 1, 1, 1),
    (TIMESTAMP(@segunda, '15:00'), 'Reforço da vacina', 'Agendado', 25.00, '222333444', 3, 2, 1, 2),
    (TIMESTAMP(@segunda + INTERVAL 1 DAY, '11:00'), 'Remoção de quisto', 'Agendado', 180.00, '999888777', 5, 3, 1, 3),
    (TIMESTAMP(@segunda, '09:30'), 'Primeira consulta', 'Agendado', 35.00, '555666777', 4, 11, 2, 1),
    (TIMESTAMP(@segunda + INTERVAL 2 DAY, '09:30'), 'Controlo de peso', 'Cancelado', NULL, '222333444', 3, 5, 1, 1);

INSERT INTO PrestacaoServico (IDPrestacao, DataHora, DetalhesGerais, TipoDiscriminador, Animal_IDAnimal, TipoServico_IDServico) VALUES
    (1, NOW() - INTERVAL 300 DAY, 'Consulta de rotina', 'Consulta', 1, 1),
    (2, NOW() - INTERVAL 299 DAY, 'Vacina anual', 'Vacinacao', 1, 2),
    (3, NOW() - INTERVAL 200 DAY, 'Medições de rotina', 'ExameFisico', 1, 4),
    (4, NOW() - INTERVAL 199 DAY, 'Análises pedidas na consulta', 'ResultadoExame', 1, 5),
    (5, NOW() - INTERVAL 120 DAY, 'Desparasitação trimestral', 'Desparasitacao', 1, 6),
    (6, NOW() - INTERVAL 90 DAY, 'Correu sem problemas', 'Cirurgia', 1, 3),
    (7, NOW() - INTERVAL 60 DAY, 'Recuperação', 'TratamentoTerapeutico', 1, 7);

INSERT INTO Consulta VALUES (1, 'Consulta de rotina', 'Sem sintomas', 'Saudável', 'Nenhuma');
INSERT INTO Vacinacao VALUES (2, 'Raiva', 'Laboratório Exemplo');
INSERT INTO ExameFisico VALUES (3, 38.5, 29.10, 95, 22);
INSERT INTO ResultadoExame VALUES (4, 'Sangue', 'Valores normais');
INSERT INTO Desparasitacao VALUES (5, 'Interna', 'Comprimido');
INSERT INTO Cirurgia VALUES (6, 'Esterilização', 'Repouso durante dez dias');
INSERT INTO TratamentoTerapeutico VALUES (7, 'Fisioterapia, duas sessões por semana');
