CREATE DATABASE IF NOT EXISTS keyfalls
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE keyfalls;

-- =====================================================
-- 1. LOCAIS E FUNCIONÁRIOS
-- =====================================================

CREATE TABLE local_prova (
    id_local INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    bairro VARCHAR(80) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    regiao VARCHAR(50),
    PRIMARY KEY (id_local)
) ENGINE=InnoDB;

CREATE TABLE funcionario (
    id_funcionario INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL,
    PRIMARY KEY (id_funcionario),
    UNIQUE (cpf)
) ENGINE=InnoDB;

-- =====================================================
-- 2. CONCURSOS, CARGOS E PROVAS
-- =====================================================

CREATE TABLE concurso (
    id_concurso INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    esfera VARCHAR(10) NOT NULL,
    taxa_inscricao DECIMAL(10,2) NOT NULL DEFAULT 0,
    data_prova DATE NOT NULL,
    PRIMARY KEY (id_concurso),
    CHECK (esfera IN ('NACIONAL', 'ESTADUAL', 'MUNICIPAL')),
    CHECK (taxa_inscricao >= 0)
) ENGINE=InnoDB;

CREATE TABLE cargo (
    id_cargo INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    id_concurso INT NOT NULL,
    PRIMARY KEY (id_cargo),
    UNIQUE (id_concurso, nome),
    FOREIGN KEY (id_concurso)
        REFERENCES concurso (id_concurso)
) ENGINE=InnoDB;

CREATE TABLE prova (
    id_prova INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    peso DECIMAL(5,2) NOT NULL DEFAULT 1,
    id_cargo INT NOT NULL,
    PRIMARY KEY (id_prova),
    FOREIGN KEY (id_cargo)
        REFERENCES cargo (id_cargo),
    CHECK (peso > 0)
) ENGINE=InnoDB;

CREATE TABLE questao (
    id_questao INT NOT NULL AUTO_INCREMENT,
    numero SMALLINT NOT NULL,
    gabarito CHAR(1) NOT NULL,
    anulada BOOLEAN NOT NULL DEFAULT FALSE,
    id_prova INT NOT NULL,
    PRIMARY KEY (id_questao),
    UNIQUE (id_prova, numero),
    FOREIGN KEY (id_prova)
        REFERENCES prova (id_prova),
    CHECK (numero > 0),
    CHECK (gabarito IN ('A', 'B', 'C', 'D', 'E'))
) ENGINE=InnoDB;

-- =====================================================
-- 3. SALAS DE PROVA
-- =====================================================

CREATE TABLE sala (
    id_sala INT NOT NULL AUTO_INCREMENT,
    numero VARCHAR(10) NOT NULL,
    id_local INT NOT NULL,
    id_funcionario INT NOT NULL,
    id_cargo INT NOT NULL,
    PRIMARY KEY (id_sala),
    UNIQUE (id_local, numero),
    FOREIGN KEY (id_local)
        REFERENCES local_prova (id_local),
    FOREIGN KEY (id_funcionario)
        REFERENCES funcionario (id_funcionario),
    FOREIGN KEY (id_cargo)
        REFERENCES cargo (id_cargo)
) ENGINE=InnoDB;

-- =====================================================
-- 4. CANDIDATOS E INSCRIÇÕES
-- =====================================================

CREATE TABLE candidato (
    id_candidato INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL,
    email VARCHAR(150) NOT NULL,
    login VARCHAR(50) NOT NULL,
    senha VARCHAR(255) NOT NULL,
    bairro VARCHAR(80),
    cidade VARCHAR(80),
    PRIMARY KEY (id_candidato),
    UNIQUE (cpf),
    UNIQUE (email),
    UNIQUE (login)
) ENGINE=InnoDB;

CREATE TABLE inscricao (
    num_inscricao INT NOT NULL AUTO_INCREMENT,
    id_candidato INT NOT NULL,
    id_cargo INT NOT NULL,
    id_sala INT,
    presente BOOLEAN NOT NULL DEFAULT FALSE,
    nota_total DECIMAL(7,2),
    classificado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (num_inscricao),
    UNIQUE (id_candidato, id_cargo),
    FOREIGN KEY (id_candidato)
        REFERENCES candidato (id_candidato),
    FOREIGN KEY (id_cargo)
        REFERENCES cargo (id_cargo),
    FOREIGN KEY (id_sala)
        REFERENCES sala (id_sala),
    CHECK (nota_total IS NULL OR nota_total >= 0)
) ENGINE=InnoDB;

-- =====================================================
-- 5. RESULTADOS E RESPOSTAS
-- =====================================================

CREATE TABLE resultado_prova (
    num_inscricao INT NOT NULL,
    id_prova INT NOT NULL,
    acertos SMALLINT NOT NULL DEFAULT 0,
    erros SMALLINT NOT NULL DEFAULT 0,
    nota DECIMAL(6,2) NOT NULL DEFAULT 0,
    aprovado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (num_inscricao, id_prova),
    FOREIGN KEY (num_inscricao)
        REFERENCES inscricao (num_inscricao),
    FOREIGN KEY (id_prova)
        REFERENCES prova (id_prova),
    CHECK (acertos >= 0),
    CHECK (erros >= 0),
    CHECK (nota >= 0)
) ENGINE=InnoDB;

CREATE TABLE resposta (
    num_inscricao INT NOT NULL,
    id_questao INT NOT NULL,
    resposta_marcada CHAR(1),
    PRIMARY KEY (num_inscricao, id_questao),
    FOREIGN KEY (num_inscricao)
        REFERENCES inscricao (num_inscricao),
    FOREIGN KEY (id_questao)
        REFERENCES questao (id_questao),
    CHECK (
        resposta_marcada IS NULL OR
        resposta_marcada IN ('A', 'B', 'C', 'D', 'E')
    )
) ENGINE=InnoDB;

-- =====================================================
-- 6. RECURSOS
-- =====================================================

CREATE TABLE recurso (
    id_recurso INT NOT NULL AUTO_INCREMENT,
    num_inscricao INT NOT NULL,
    id_questao INT NOT NULL,
    justificativa TEXT NOT NULL,
    resultado VARCHAR(15) NOT NULL DEFAULT 'PENDENTE',
    PRIMARY KEY (id_recurso),
    FOREIGN KEY (num_inscricao)
        REFERENCES inscricao (num_inscricao),
    FOREIGN KEY (id_questao)
        REFERENCES questao (id_questao),
    CHECK (resultado IN ('PENDENTE', 'DEFERIDO', 'INDEFERIDO'))
) ENGINE=InnoDB;

-- =====================================================
-- 7. BOLETOS E ISENÇÕES
-- =====================================================

CREATE TABLE boleto (
    id_boleto INT NOT NULL AUTO_INCREMENT,
    num_inscricao INT NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    vencimento DATE NOT NULL,
    pago BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_boleto),
    UNIQUE (num_inscricao),
    FOREIGN KEY (num_inscricao)
        REFERENCES inscricao (num_inscricao),
    CHECK (valor >= 0)
) ENGINE=InnoDB;

CREATE TABLE isencao (
    id_isencao INT NOT NULL AUTO_INCREMENT,
    num_inscricao INT NOT NULL,
    resultado VARCHAR(15) NOT NULL DEFAULT 'PENDENTE',
    data_resultado DATE,
    email_enviado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_isencao),
    UNIQUE (num_inscricao),
    FOREIGN KEY (num_inscricao)
        REFERENCES inscricao (num_inscricao),
    CHECK (resultado IN ('PENDENTE', 'DEFERIDO', 'INDEFERIDO'))
) ENGINE=InnoDB;


-- =====================================================
-- 8. FUNCIONALIDADE: ALOCAÇÃO DE CANDIDATOS
-- =====================================================

DELIMITER $$

CREATE PROCEDURE alocar_candidato(
    IN p_num_inscricao INT,
    IN p_id_sala INT
)
BEGIN
    -- Verifica se a inscrição existe
    IF NOT EXISTS (
        SELECT 1
        FROM inscricao
        WHERE num_inscricao = p_num_inscricao
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inscrição não encontrada';
    END IF;

    -- Verifica se a sala existe
    IF NOT EXISTS (
        SELECT 1
        FROM sala
        WHERE id_sala = p_id_sala
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sala não encontrada';
    END IF;

    -- Verifica se o cargo da inscrição corresponde ao da sala
    IF NOT EXISTS (
        SELECT 1
        FROM inscricao i
        INNER JOIN sala s
            ON s.id_sala = p_id_sala
            AND s.id_cargo = i.id_cargo
        WHERE i.num_inscricao = p_num_inscricao
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'O cargo da inscrição não corresponde ao cargo da sala';
    END IF;

    -- Realiza a alocação do candidato
    UPDATE inscricao
    SET id_sala = p_id_sala
    WHERE num_inscricao = p_num_inscricao;

END$$


-- =====================================================
-- 9. FUNCIONALIDADE: ALOCAÇÃO DE FUNCIONÁRIOS
-- =====================================================

CREATE PROCEDURE alocar_funcionario(
    IN p_id_funcionario INT,
    IN p_id_sala INT
)
BEGIN
    -- Verifica se o funcionário existe
    IF NOT EXISTS (
        SELECT 1
        FROM funcionario
        WHERE id_funcionario = p_id_funcionario
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Funcionário não encontrado';
    END IF;

    -- Verifica se a sala existe
    IF NOT EXISTS (
        SELECT 1
        FROM sala
        WHERE id_sala = p_id_sala
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sala não encontrada';
    END IF;

    -- Realiza a alocação do funcionário
    UPDATE sala
    SET id_funcionario = p_id_funcionario
    WHERE id_sala = p_id_sala;

END$$

DELIMITER ;