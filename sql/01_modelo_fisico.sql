-- KeyFalls - Modelo Físico Simplificado
-- Compatível com MySQL 8.0.16 ou superior

CREATE DATABASE IF NOT EXISTS keyfalls
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE keyfalls;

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

CREATE TABLE candidato (
    id_candidato INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL,
    email VARCHAR(150) NOT NULL,
    login VARCHAR(50) NOT NULL,
    senha VARCHAR(255) NOT NULL,
    bairro VARCHAR(80),
)