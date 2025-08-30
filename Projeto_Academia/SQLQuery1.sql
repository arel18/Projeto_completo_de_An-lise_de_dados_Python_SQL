-- schema_academia.sql
-- Projeto de exemplo: banco de dados para uma academia (SQL Server)
-- Conteúdo: criação do banco, schema, tabelas, seed, funções, views, procedures e triggers.

-- --------------------------------------------------
-- 00 - criar/limpar database e schema
-- --------------------------------------------------
IF DB_ID('AcademiaDB') IS NOT NULL
BEGIN
    ALTER DATABASE AcademiaDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AcademiaDB;
END
GO

CREATE DATABASE AcademiaDB;
GO
USE AcademiaDB;
GO

CREATE SCHEMA academia AUTHORIZATION dbo;
GO

-- --------------------------------------------------
-- 01 - tabelas principais
-- --------------------------------------------------

-- MEMBRO (clientes da academia)
CREATE TABLE academia.Membro (
    MembroId      INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(150) NOT NULL,
    Cpf           CHAR(11) NULL UNIQUE,
    Email         NVARCHAR(150) NULL,
    Telefone      VARCHAR(20) NULL,
    DtNascimento  DATE NULL,
    DtCadastro    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    Status        VARCHAR(20) NOT NULL DEFAULT 'ATIVO' CHECK (Status IN ('ATIVO','INATIVO','SUSPENSO'))
);

-- PLANO (tipo de assinatura)
CREATE TABLE academia.Plano (
    PlanoId       INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(100) NOT NULL,
    DuracaoMeses  INT NOT NULL CHECK (DuracaoMeses > 0),
    PrecoMensal   DECIMAL(10,2) NOT NULL CHECK (PrecoMensal >= 0),
    Ativo         BIT NOT NULL DEFAULT 1
);

-- MATRÍCULA (assinatura do membro - histórico)
CREATE TABLE academia.Matricula (
    MatriculaId   INT IDENTITY PRIMARY KEY,
    MembroId      INT NOT NULL,
    PlanoId       INT NOT NULL,
    DtInicio      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    DtFim         DATETIME2 NOT NULL,
    ValorPago     DECIMAL(10,2) NOT NULL CHECK (ValorPago >= 0),
    Ativa         BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Matricula_Membro FOREIGN KEY (MembroId) REFERENCES academia.Membro(MembroId),
    CONSTRAINT FK_Matricula_Plano FOREIGN KEY (PlanoId) REFERENCES academia.Plano(PlanoId)
);

-- INSTRUTOR
CREATE TABLE academia.Instrutor (
    InstrutorId   INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(150) NOT NULL,
    Especialidade NVARCHAR(120) NULL,
    Ativo         BIT NOT NULL DEFAULT 1
);

-- SALA
CREATE TABLE academia.Sala (
    SalaId        INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(80) NOT NULL,
    Localizacao   NVARCHAR(120) NULL,
    Capacidade    INT NOT NULL CHECK (Capacidade > 0)
);

-- CATÁLOGO DE AULAS (tipos de aula, ex: Spinning, Yoga)
CREATE TABLE academia.AulaCatalogo (
    AulaId        INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(120) NOT NULL,
    Descricao     NVARCHAR(500) NULL,
    DuracaoMin    INT NULL CHECK (DuracaoMin > 0),
    Ativo         BIT NOT NULL DEFAULT 1
);

-- SESSÃO DE AULA (uma ocorrência agendada de uma aula)
CREATE TABLE academia.SessaoAula (
    SessaoId      INT IDENTITY PRIMARY KEY,
    AulaId        INT NOT NULL,
    InstrutorId   INT NULL,
    SalaId        INT NULL,
    DtInicio      DATETIME2 NOT NULL,
    DtFim         DATETIME2 NOT NULL,
    Observacao    NVARCHAR(4000) NULL,
    CONSTRAINT FK_Sessao_Aula FOREIGN KEY (AulaId) REFERENCES academia.AulaCatalogo(AulaId),
    CONSTRAINT FK_Sessao_Instrutor FOREIGN KEY (InstrutorId) REFERENCES academia.Instrutor(InstrutorId),
    CONSTRAINT FK_Sessao_Sala FOREIGN KEY (SalaId) REFERENCES academia.Sala(SalaId)
);

-- INSCRIÇÃO/RESERVA DE MEMBRO PARA UMA SESSÃO
CREATE TABLE academia.InscricaoAula (
    InscricaoId   INT IDENTITY PRIMARY KEY,
    SessaoId      INT NOT NULL,
    MembroId      INT NOT NULL,
    DtInscricao   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    Status        VARCHAR(20) NOT NULL DEFAULT 'CONFIRMADA' CHECK (Status IN ('CONFIRMADA','CANCELADA','FALTADO','PRESENTE')),
    CONSTRAINT UQ_Inscricao_Sessao_Membro UNIQUE (SessaoId, MembroId),
    CONSTRAINT FK_Inscricao_Sessao FOREIGN KEY (SessaoId) REFERENCES academia.SessaoAula(SessaoId),
    CONSTRAINT FK_Inscricao_Membro FOREIGN KEY (MembroId) REFERENCES academia.Membro(MembroId)
);

-- REGISTRO DE PRESENÇA (check-in)
CREATE TABLE academia.RegistroPresenca (
    RegistroId    INT IDENTITY PRIMARY KEY,
    MembroId      INT NOT NULL,
    DtRegistro    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    Tipo          VARCHAR(10) NOT NULL CHECK (Tipo IN ('ENTRADA','SAIDA')),
    CONSTRAINT FK_Presenca_Membro FOREIGN KEY (MembroId) REFERENCES academia.Membro(MembroId)
);

-- PAGAMENTO (pagamentos de matrículas ou avulsos)
CREATE TABLE academia.Pagamento (
    PagamentoId   INT IDENTITY PRIMARY KEY,
    MatriculaId   INT NULL, -- pode ser NULL para pagamentos avulsos
    MembroId      INT NOT NULL,
    Valor         DECIMAL(10,2) NOT NULL CHECK (Valor >= 0),
    Forma         VARCHAR(20) NOT NULL CHECK (Forma IN ('DINHEIRO','CARTAO','PIX','BOLETO')),
    DtPagamento   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    Observacao    NVARCHAR(500) NULL,
    CONSTRAINT FK_Pagamento_Matricula FOREIGN KEY (MatriculaId) REFERENCES academia.Matricula(MatriculaId),
    CONSTRAINT FK_Pagamento_Membro FOREIGN KEY (MembroId) REFERENCES academia.Membro(MembroId)
);

-- PRODUTOS (opcional: suplementos/loja)
CREATE TABLE academia.Produto (
    ProdutoId     INT IDENTITY PRIMARY KEY,
    Nome          NVARCHAR(150) NOT NULL,
    PrecoCusto    DECIMAL(10,2) NULL CHECK (PrecoCusto >= 0),
    PrecoVenda    DECIMAL(10,2) NOT NULL CHECK (PrecoVenda >= 0),
    QtdeEstoque   INT NOT NULL DEFAULT 0 CHECK (QtdeEstoque >= 0),
    Ativo         BIT NOT NULL DEFAULT 1
);

-- VENDA DE PRODUTOS (simples)
CREATE TABLE academia.VendaProduto (
    VendaId       INT IDENTITY PRIMARY KEY,
    MembroId      INT NOT NULL,
    DtVenda       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ValorTotal    DECIMAL(10,2) NOT NULL CHECK (ValorTotal >= 0),
    CONSTRAINT FK_Venda_Membro FOREIGN KEY (MembroId) REFERENCES academia.Membro(MembroId)
);

CREATE TABLE academia.VendaItem (
    VendaItemId   INT IDENTITY PRIMARY KEY,
    VendaId       INT NOT NULL,
    ProdutoId     INT NOT NULL,
    Qtde          INT NOT NULL CHECK (Qtde > 0),
    PrecoUnitario DECIMAL(10,2) NOT NULL CHECK (PrecoUnitario >= 0),
    CONSTRAINT FK_VendaItem_Venda FOREIGN KEY (VendaId) REFERENCES academia.VendaProduto(VendaId),
    CONSTRAINT FK_VendaItem_Produto FOREIGN KEY (ProdutoId) REFERENCES academia.Produto(ProdutoId)
);

-- Índices úteis
CREATE INDEX IX_Membro_Cpf ON academia.Membro(Cpf);
CREATE INDEX IX_Matricula_Membro ON academia.Matricula(MembroId);
CREATE INDEX IX_Sessao_DtInicio ON academia.SessaoAula(DtInicio);
CREATE INDEX IX_Inscricao_Sessao ON academia.InscricaoAula(SessaoId);

-- --------------------------------------------------
-- 02 - seed (dados de exemplo)
-- --------------------------------------------------
INSERT INTO academia.Plano (Nome, DuracaoMeses, PrecoMensal) VALUES
('Mensal',1,120.00),
('Trimestral',3,110.00),
('Anual',12,95.00);

INSERT INTO academia.Membro (Nome, Cpf, Email, Telefone, DtNascimento) VALUES
('Ana Pereira','12345678901','ana@mail.com','11988887777','1990-05-10'),
('Bruno Alves','98765432100','bruno@mail.com','11977776666','1985-11-20'),
('Carlos Dias',NULL,'carlos@mail.com',NULL,'2000-02-28');

INSERT INTO academia.Instrutor (Nome, Especialidade) VALUES
('Mariana Costa','Yoga'),
('Lucas Silva','Spinning');

INSERT INTO academia.Sala (Nome, Localizacao, Capacidade) VALUES
('Sala A','Térreo',30),
('Sala B','2º andar',20);

INSERT INTO academia.AulaCatalogo (Nome, Descricao, DuracaoMin) VALUES
('Yoga Hatha','Aula de Yoga para alongamento e respiração',60),
('Spinning Intenso','Treino cardiovascular em bicicleta',45);

-- Criar 3 sessões no futuro usando DATEADD
INSERT INTO academia.SessaoAula (AulaId, InstrutorId, SalaId, DtInicio, DtFim)
VALUES
(1,1,1, DATEADD(day,2, SYSUTCDATETIME()), DATEADD(minute,60, DATEADD(day,2,SYSUTCDATETIME()))),
(1,1,1, DATEADD(day,4, SYSUTCDATETIME()), DATEADD(minute,60, DATEADD(day,4,SYSUTCDATETIME()))),
(2,2,2, DATEADD(day,1, SYSUTCDATETIME()), DATEADD(minute,45, DATEADD(day,1,SYSUTCDATETIME())));

-- Criar uma matrícula (MatriculaId gerada automaticamente)
DECLARE @PlanoMensal INT = (SELECT TOP 1 PlanoId FROM academia.Plano WHERE Nome='Mensal');
DECLARE @MembroAna INT = (SELECT TOP 1 MembroId FROM academia.Membro WHERE Nome='Ana Pereira');

INSERT INTO academia.Matricula (MembroId, PlanoId, DtInicio, DtFim, ValorPago)
VALUES (@MembroAna, @PlanoMensal, SYSUTCDATETIME(), DATEADD(month,1,SYSUTCDATETIME()), 120.00);

-- Inscrições de exemplo: Ana reserva primeira sessão
DECLARE @Sessao1 INT = (SELECT TOP 1 SessaoId FROM academia.SessaoAula ORDER BY DtInicio);
INSERT INTO academia.InscricaoAula (SessaoId, MembroId) VALUES (@Sessao1, @MembroAna);

-- Pagamento exemplo
INSERT INTO academia.Pagamento (MatriculaId, MembroId, Valor, Forma)
VALUES ((SELECT TOP 1 MatriculaId FROM academia.Matricula WHERE MembroId=@MembroAna ORDER BY DtInicio DESC), @MembroAna, 120.00, 'PIX');

-- Venda de produto exemplo
INSERT INTO academia.Produto (Nome, PrecoCusto, PrecoVenda, QtdeEstoque) VALUES
('Whey Protein 1kg', 80.00, 150.00, 10);

DECLARE @ProdutoId INT = (SELECT TOP 1 ProdutoId FROM academia.Produto);
INSERT INTO academia.VendaProduto (MembroId, ValorTotal) VALUES (@MembroAna, 150.00);
INSERT INTO academia.VendaItem (VendaId, ProdutoId, Qtde, PrecoUnitario) VALUES ((SELECT TOP 1 VendaId FROM academia.VendaProduto ORDER BY DtVenda DESC), @ProdutoId, 1, 150.00);

-- --------------------------------------------------
-- 03 - funções, views e TVF
-- --------------------------------------------------

-- função para calcular idade corretamente
CREATE OR ALTER FUNCTION academia.ufn_Idade(@DtNascimento DATE)
RETURNS INT
AS
BEGIN
    IF @DtNascimento IS NULL RETURN NULL;
    DECLARE @idade INT = DATEDIFF(year, @DtNascimento, CAST(SYSUTCDATETIME() AS DATE))
        - CASE WHEN DATEADD(year, DATEDIFF(year, @DtNascimento, CAST(SYSUTCDATETIME() AS DATE)), @DtNascimento) > CAST(SYSUTCDATETIME() AS DATE) THEN 1 ELSE 0 END;
    RETURN @idade;
END;
GO

-- view: membros ativos com idade e plano atual (se houver)
CREATE OR ALTER VIEW academia.v_MembrosAtivos
AS
SELECT m.MembroId, m.Nome, m.Cpf, m.Email, m.Telefone, m.DtCadastro, dbo.ufn_Idade(m.DtNascimento) AS Idade,
       mt.MatriculaId, pl.Nome AS Plano, mt.DtInicio, mt.DtFim, mt.Ativa
FROM academia.Membro m
LEFT JOIN (
    SELECT * FROM academia.Matricula WHERE Ativa = 1
) mt ON mt.MembroId = m.MembroId
LEFT JOIN academia.Plano pl ON pl.PlanoId = mt.PlanoId
WHERE m.Status = 'ATIVO';
GO

-- view: faturamento mensal (pagamentos)
CREATE OR ALTER VIEW academia.v_FaturamentoMensal
AS
SELECT FORMAT(p.DtPagamento,'yyyy-MM') AS AnoMes, SUM(p.Valor) AS Faturamento
FROM academia.Pagamento p
GROUP BY FORMAT(p.DtPagamento,'yyyy-MM');
GO

-- view: ocupação das próximas sessões
CREATE OR ALTER VIEW academia.v_OcupacaoSessoes
AS
SELECT s.SessaoId, ac.Nome AS Aula, s.DtInicio, s.DtFim, sl.Nome AS Sala, sl.Capacidade,
       (SELECT COUNT(*) FROM academia.InscricaoAula i WHERE i.SessaoId = s.SessaoId AND i.Status = 'CONFIRMADA') AS QtdeInscritos,
       sl.Capacidade - (SELECT COUNT(*) FROM academia.InscricaoAula i WHERE i.SessaoId = s.SessaoId AND i.Status = 'CONFIRMADA') AS VagasRestantes
FROM academia.SessaoAula s
JOIN academia.AulaCatalogo ac ON ac.AulaId = s.AulaId
LEFT JOIN academia.Sala sl ON sl.SalaId = s.SalaId
WHERE s.DtInicio >= CAST(SYSUTCDATETIME() AS DATE);
GO

-- --------------------------------------------------
-- 04 - procedures de negócio
-- --------------------------------------------------

-- criar matrícula (insere e calcula DtFim a partir do plano)
CREATE OR ALTER PROCEDURE academia.sp_CriarMatricula
    @MembroId INT,
    @PlanoId INT,
    @DtInicio DATETIME2 = NULL,
    @ValorPago DECIMAL(10,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @DtInicio IS NULL SET @DtInicio = SYSUTCDATETIME();

    DECLARE @Duracao INT = (SELECT DuracaoMeses FROM academia.Plano WHERE PlanoId = @PlanoId);
    IF @Duracao IS NULL
    BEGIN
        THROW 51000, 'Plano nao encontrado.', 1;
    END

    DECLARE @DtFim DATETIME2 = DATEADD(month, @Duracao, @DtInicio);
    IF @ValorPago IS NULL SET @ValorPago = (SELECT PrecoMensal FROM academia.Plano WHERE PlanoId = @PlanoId) * @Duracao;

    INSERT INTO academia.Matricula (MembroId, PlanoId, DtInicio, DtFim, ValorPago)
    VALUES (@MembroId, @PlanoId, @DtInicio, @DtFim, @ValorPago);

    -- opcional: definir como Ativa e marcar matrículas anteriores como inativas
    UPDATE academia.Matricula SET Ativa = 0 WHERE MembroId = @MembroId AND MatriculaId <> SCOPE_IDENTITY();
END;
GO

-- reservar/inscrever em uma sessão (com checagens)
CREATE OR ALTER PROCEDURE academia.sp_ReservarSessao
    @SessaoId INT,
    @MembroId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRAN;
    BEGIN TRY
        -- 1) valida sessão
        IF NOT EXISTS (SELECT 1 FROM academia.SessaoAula WHERE SessaoId = @SessaoId)
            THROW 51001, 'Sessao nao encontrada.', 1;

        -- 2) valida membro e matrícula ativa
        IF NOT EXISTS (
            SELECT 1 FROM academia.Matricula WHERE MembroId = @MembroId AND Ativa = 1 AND DtInicio <= SYSUTCDATETIME() AND DtFim >= SYSUTCDATETIME()
        )
            THROW 51002, 'Membro sem matricula ativa.', 1;

        -- 3) checar se já inscrito
        IF EXISTS (SELECT 1 FROM academia.InscricaoAula WHERE SessaoId = @SessaoId AND MembroId = @MembroId AND Status = 'CONFIRMADA')
            THROW 51003, 'Membro ja inscrito nesta sessao.', 1;

        -- 4) checar capacidade
        DECLARE @SalaId INT = (SELECT SalaId FROM academia.SessaoAula WHERE SessaoId = @SessaoId);
        IF @SalaId IS NULL
            THROW 51004, 'Sessao sem sala atribuida; impossivel checar capacidade.', 1;

        DECLARE @Capacidade INT = (SELECT Capacidade FROM academia.Sala WHERE SalaId = @SalaId);
        DECLARE @Inscritos INT = (SELECT COUNT(*) FROM academia.InscricaoAula WHERE SessaoId = @SessaoId AND Status = 'CONFIRMADA');

        IF @Inscritos >= @Capacidade
            THROW 51005, 'Vagas esgotadas para esta sessao.', 1;

        -- 5) inserir inscrição
        INSERT INTO academia.InscricaoAula (SessaoId, MembroId) VALUES (@SessaoId, @MembroId);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

-- registrar check-in do membro (entrada)
CREATE OR ALTER PROCEDURE academia.sp_CheckIn
    @MembroId INT,
    @Tipo VARCHAR(10) = 'ENTRADA'
AS
BEGIN
    SET NOCOUNT ON;
    IF @Tipo NOT IN ('ENTRADA','SAIDA') THROW 51006, 'Tipo invalido.', 1;

    INSERT INTO academia.RegistroPresenca (MembroId, Tipo) VALUES (@MembroId, @Tipo);
END;
GO

-- cancelar inscricao
CREATE OR ALTER PROCEDURE academia.sp_CancelarInscricao
    @InscricaoId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE academia.InscricaoAula SET Status = 'CANCELADA' WHERE InscricaoId = @InscricaoId;
END;
GO

-- --------------------------------------------------
-- 05 - triggers (seguranca contra overbooking)
-- --------------------------------------------------

CREATE OR ALTER TRIGGER academia.trg_PreventOverbooking
ON academia.InscricaoAula
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Para cada sessão afetada, garanta que inscritos <= capacidade
    ;WITH SessaoInserted AS (
        SELECT DISTINCT SessaoId FROM inserted
    )
    SELECT
        s.SessaoId,
        sl.Capacidade,
        (SELECT COUNT(*) FROM academia.InscricaoAula i WHERE i.SessaoId = s.SessaoId AND i.Status = 'CONFIRMADA') AS QtdeInscritos
    INTO #tmp
    FROM SessaoInserted s
    JOIN academia.SessaoAula sa ON sa.SessaoId = s.SessaoId
    JOIN academia.Sala sl ON sl.SalaId = sa.SalaId;

    IF EXISTS (SELECT 1 FROM #tmp WHERE QtdeInscritos > Capacidade)
    BEGIN
        DROP TABLE #tmp;
        THROW 52000, 'Operacao violaria capacidade da sala (overbooking).', 1;
    END
    DROP TABLE #tmp;
END;
GO

-- --------------------------------------------------
-- 06 - exemplos de consultas úteis (comentadas)
-- --------------------------------------------------
-- 1) listar membros ativos: SELECT * FROM academia.v_MembrosAtivos;
-- 2) ver ocupacao das sessoes futuras: SELECT * FROM academia.v_OcupacaoSessoes ORDER BY DtInicio;
-- 3) faturamento mensal: SELECT * FROM academia.v_FaturamentoMensal ORDER BY AnoMes DESC;
-- 4) reservar (usando procedure): EXEC academia.sp_ReservarSessao @SessaoId=1, @MembroId=1;
-- 5) criar matricula (usando procedure): EXEC academia.sp_CriarMatricula @MembroId=1, @PlanoId=1;

-- --------------------------------------------------
-- 07 - segurança / roles (exemplo)
-- --------------------------------------------------
CREATE ROLE app_read;
CREATE ROLE app_write;
GRANT SELECT ON SCHEMA::academia TO app_read;
GRANT INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::academia TO app_write;

-- --------------------------------------------------
-- FIM do script
-- --------------------------------------------------

 --1) listar membros ativos: SELECT * FROM academia.v_MembrosAtivos;
-- 2) ver ocupacao das sessoes futuras: SELECT * FROM academia.v_OcupacaoSessoes ORDER BY DtInicio;
-- 3) faturamento mensal: SELECT * FROM academia.v_FaturamentoMensal ORDER BY AnoMes DESC;
-- 4) reservar (usando procedure): EXEC academia.sp_ReservarSessao @SessaoId=1, @MembroId=1;
-- 5) criar matricula (usando procedure): EXEC academia.sp_CriarMatricula @MembroId=1, @PlanoId=1;

SELECT * FROM academia.v_FaturamentoMensal;

SELECT * FROM academia.v_OcupacaoSessoes ORDER BY DtInicio;

SELECT * FROM academia.v_FaturamentoMensal ORDER BY AnoMes DESC;

EXEC academia.sp_ReservarSessao @SessaoId=1, @MembroId=1;
EXEC academia.sp_CriarMatricula @MembroId=1, @Planoid=1;