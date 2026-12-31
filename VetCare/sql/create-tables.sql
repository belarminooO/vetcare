-- Cria a base de dados do VetCare.
-- Foi reconstruída a partir das consultas da aplicação e da vista original.
-- Atenção: apaga a base de dados VetCare, se já existir.

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS VetCare;
CREATE DATABASE VetCare CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE VetCare;

-- Clientes

CREATE TABLE Cliente (
    NIF CHAR(9) PRIMARY KEY,
    NomeCompleto VARCHAR(150) NOT NULL,
    Contactos VARCHAR(255),
    Morada VARCHAR(255),
    Distrito VARCHAR(80),
    Concelho VARCHAR(80),
    Freguesia VARCHAR(80),
    PreferenciasLinguisticas VARCHAR(100),
    TipoCliente ENUM('Pessoa', 'Empresa') NOT NULL
);

CREATE TABLE ClientePessoa (
    NIF CHAR(9) PRIMARY KEY,
    FOREIGN KEY (NIF) REFERENCES Cliente(NIF) ON DELETE CASCADE
);

CREATE TABLE ClienteEmpresa (
    NIF CHAR(9) PRIMARY KEY,
    CapitalSocial DECIMAL(15,2),
    FOREIGN KEY (NIF) REFERENCES Cliente(NIF) ON DELETE CASCADE
);

-- Animais

CREATE TABLE Catalogo (
    NomeComum VARCHAR(80) PRIMARY KEY,
    NomeCientifico VARCHAR(120),
    RegimeAlimentar VARCHAR(120),
    PadroesAtividade VARCHAR(120),
    Vocalizacao VARCHAR(120),
    ExpectativaVida INT NOT NULL,
    PesoAdulto DECIMAL(6,2) NOT NULL,
    ComprimentoAdulto DECIMAL(6,2),
    Porte VARCHAR(40),
    PredisposicoesGeneticas TEXT,
    CuidadosEspecificos TEXT
);

CREATE TABLE Animal (
    IDAnimal INT AUTO_INCREMENT PRIMARY KEY,
    Nome VARCHAR(80) NOT NULL,
    Raca VARCHAR(80),
    Sexo ENUM('M', 'F'),
    DataNascimento DATE NOT NULL,
    Filiacao VARCHAR(255),
    EstadoReprodutivo VARCHAR(40),
    Alergias VARCHAR(255),
    Cores VARCHAR(120),
    PesoAtual DECIMAL(6,2),
    CaracteristicasDistintivas TEXT,
    NumeroTransponder VARCHAR(20) UNIQUE,
    Fotografia MEDIUMBLOB,
    Cliente_NIF CHAR(9) NOT NULL,
    Catalogo_NomeComum VARCHAR(80) NOT NULL,
    FOREIGN KEY (Cliente_NIF) REFERENCES Cliente(NIF),
    FOREIGN KEY (Catalogo_NomeComum) REFERENCES Catalogo(NomeComum)
);

-- Clínicas, profissionais e horários

CREATE TABLE Clinica (
    IDClinica INT AUTO_INCREMENT PRIMARY KEY,
    Localidade VARCHAR(120) NOT NULL,
    MoradaCompleta VARCHAR(255),
    CoordenadasGeograficas VARCHAR(60)
);

CREATE TABLE Veterinario (
    NLicenca VARCHAR(20) PRIMARY KEY,
    Nome VARCHAR(150) NOT NULL
);

CREATE TABLE TipoServico (
    IDServico INT PRIMARY KEY,
    Nome VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Horario (
    IDHorario INT AUTO_INCREMENT PRIMARY KEY,
    DiaSemana ENUM('Segunda', 'Terca', 'Quarta', 'Quinta', 'Sexta', 'Sabado', 'Domingo') NOT NULL,
    HoraInicio TIME NOT NULL,
    HoraFim TIME NOT NULL,
    Clinica_IDClinica INT NOT NULL,
    FOREIGN KEY (Clinica_IDClinica) REFERENCES Clinica(IDClinica),
    CHECK (HoraInicio < HoraFim)
);

CREATE TABLE Escalonamento (
    IDHorario INT,
    IDServico INT,
    NLicenca VARCHAR(20) NOT NULL,
    PRIMARY KEY (IDHorario, IDServico),
    FOREIGN KEY (IDHorario) REFERENCES Horario(IDHorario),
    FOREIGN KEY (IDServico) REFERENCES TipoServico(IDServico),
    FOREIGN KEY (NLicenca) REFERENCES Veterinario(NLicenca)
);

-- Agendamentos (cada marcação dura 30 minutos)

CREATE TABLE Agendamento (
    IDAgendamento INT AUTO_INCREMENT PRIMARY KEY,
    DataHoraInicio DATETIME NOT NULL,
    DataHoraFim DATETIME AS (DataHoraInicio + INTERVAL 30 MINUTE) STORED,
    Motivo TEXT,
    Status VARCHAR(20) NOT NULL DEFAULT 'Agendado',
    Custo DECIMAL(8,2),
    Cliente_NIF CHAR(9) NOT NULL,
    Animal_IDAnimal INT,
    IDHorario INT NOT NULL,
    Clinica_IDClinica INT NOT NULL,
    TipoServico_IDServico INT NOT NULL,
    FOREIGN KEY (Cliente_NIF) REFERENCES Cliente(NIF),
    FOREIGN KEY (Animal_IDAnimal) REFERENCES Animal(IDAnimal),
    FOREIGN KEY (IDHorario) REFERENCES Horario(IDHorario),
    FOREIGN KEY (Clinica_IDClinica) REFERENCES Clinica(IDClinica),
    FOREIGN KEY (TipoServico_IDServico) REFERENCES TipoServico(IDServico)
);

-- Histórico clínico: uma tabela base e uma tabela para cada tipo

CREATE TABLE PrestacaoServico (
    IDPrestacao INT AUTO_INCREMENT PRIMARY KEY,
    DataHora DATETIME NOT NULL,
    DetalhesGerais TEXT,
    TipoDiscriminador VARCHAR(40) NOT NULL,
    Animal_IDAnimal INT NOT NULL,
    Agendamento_IDAgendamento INT,
    TipoServico_IDServico INT NOT NULL,
    FOREIGN KEY (Animal_IDAnimal) REFERENCES Animal(IDAnimal),
    FOREIGN KEY (Agendamento_IDAgendamento) REFERENCES Agendamento(IDAgendamento),
    FOREIGN KEY (TipoServico_IDServico) REFERENCES TipoServico(IDServico)
);

CREATE TABLE Consulta (
    IDPrestacao INT PRIMARY KEY,
    Motivo TEXT,
    Sintomas TEXT,
    Diagnostico TEXT,
    MedicacaoPrescrita TEXT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE ExameFisico (
    IDPrestacao INT PRIMARY KEY,
    Temperatura DECIMAL(4,1),
    Peso DECIMAL(6,2),
    FrequenciaCardiaca INT,
    FrequenciaRespiratoria INT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE ResultadoExame (
    IDPrestacao INT PRIMARY KEY,
    TipoExame VARCHAR(100),
    ResultadoDetalhado TEXT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE Vacinacao (
    IDPrestacao INT PRIMARY KEY,
    TipoVacina VARCHAR(255),
    Fabricante VARCHAR(100),
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE Desparasitacao (
    IDPrestacao INT PRIMARY KEY,
    Tipo VARCHAR(50),
    ProdutosUtilizados TEXT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE Cirurgia (
    IDPrestacao INT PRIMARY KEY,
    TipoCirurgia VARCHAR(255),
    NotasPosOperatorias TEXT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

CREATE TABLE TratamentoTerapeutico (
    IDPrestacao INT PRIMARY KEY,
    Descricao TEXT,
    FOREIGN KEY (IDPrestacao) REFERENCES PrestacaoServico(IDPrestacao) ON DELETE CASCADE
);

-- Junta todos os tipos de registo numa só lista

CREATE VIEW HistoricoClinico AS
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       CONCAT(c.Motivo, IFNULL(CONCAT(' - Dx: ', c.Diagnostico), '')) AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
LEFT JOIN Consulta c ON ps.IDPrestacao = c.IDPrestacao
WHERE ps.TipoDiscriminador = 'Consulta'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       IFNULL(CONCAT('Temp: ', ef.Temperatura, '°C, Peso: ', ef.Peso, 'kg'), ps.DetalhesGerais) AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN ExameFisico ef ON ps.IDPrestacao = ef.IDPrestacao
WHERE ps.TipoDiscriminador = 'ExameFisico'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       re.ResultadoDetalhado AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN ResultadoExame re ON ps.IDPrestacao = re.IDPrestacao
WHERE ps.TipoDiscriminador = 'ResultadoExame'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       CONCAT(v.TipoVacina, ' (', v.Fabricante, ')') AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN Vacinacao v ON ps.IDPrestacao = v.IDPrestacao
WHERE ps.TipoDiscriminador = 'Vacinacao'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       CONCAT(d.Tipo, ': ', d.ProdutosUtilizados) AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN Desparasitacao d ON ps.IDPrestacao = d.IDPrestacao
WHERE ps.TipoDiscriminador = 'Desparasitacao'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       CONCAT(ci.TipoCirurgia, IFNULL(CONCAT(' - Notas: ', ci.NotasPosOperatorias), '')) AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN Cirurgia ci ON ps.IDPrestacao = ci.IDPrestacao
WHERE ps.TipoDiscriminador = 'Cirurgia'
UNION ALL
SELECT ps.Animal_IDAnimal AS IDAnimal,
       ps.TipoDiscriminador AS Tipo,
       ps.DataHora AS DataHora,
       ts.Nome AS TipoGenerico,
       tt.Descricao AS Detalhes
FROM PrestacaoServico ps
JOIN TipoServico ts ON ps.TipoServico_IDServico = ts.IDServico
JOIN TratamentoTerapeutico tt ON ps.IDPrestacao = tt.IDPrestacao
WHERE ps.TipoDiscriminador = 'TratamentoTerapeutico';
