-- =========================================================================
-- Sistema de Gestao para Consultorio Odontologico (OdontoGestao)
-- Schema PostgreSQL + Trigger de Imutabilidade de Auditoria LGPD
-- =========================================================================

CREATE TABLE IF NOT EXISTS pacientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(180) NOT NULL,
    telefone VARCHAR(30),
    email VARCHAR(180),
    cpf VARCHAR(20) UNIQUE,
    data_nascimento DATE,
    historico_clinico TEXT DEFAULT '',
    consentimento_lgpd BOOLEAN NOT NULL DEFAULT FALSE,
    data_consentimento_lgpd TIMESTAMPTZ,
    origem_legado BOOLEAN NOT NULL DEFAULT FALSE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_pacientes_nome ON pacientes (nome);

CREATE TABLE IF NOT EXISTS consultas (
    id SERIAL PRIMARY KEY,
    paciente_id INTEGER NOT NULL REFERENCES pacientes(id) ON DELETE CASCADE,
    data_hora TIMESTAMPTZ NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'agendada'
        CHECK (status IN ('agendada', 'realizada', 'cancelada')),
    procedimentos TEXT DEFAULT '',
    observacoes TEXT DEFAULT '',
    origem_legado BOOLEAN NOT NULL DEFAULT FALSE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_consultas_data_hora ON consultas (data_hora);
CREATE INDEX IF NOT EXISTS idx_consultas_paciente ON consultas (paciente_id);

CREATE TABLE IF NOT EXISTS configuracoes (
    id INTEGER PRIMARY KEY DEFAULT 1,
    meses_alerta_ausencia INTEGER NOT NULL DEFAULT 6 CHECK (meses_alerta_ausencia BETWEEN 1 AND 60),
    modelo_msg_aniversario TEXT NOT NULL DEFAULT 'Olá {nome}! Desejamos um feliz aniversário cheio de saúde e motivos para sorrir. Conte sempre conosco!',
    modelo_msg_retorno TEXT NOT NULL DEFAULT 'Olá {nome}, faz algum tempo desde sua última avaliação odontológica. Gostaria de agendar seu retorno preventivo?',
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO configuracoes (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    autor VARCHAR(180) NOT NULL,
    entidade VARCHAR(60) NOT NULL,
    entidade_id INTEGER NOT NULL,
    acao VARCHAR(60) NOT NULL,
    detalhes JSONB NOT NULL,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_criado_em ON audit_logs (criado_em DESC);

-- Imutabilidade LGPD: bloqueia UPDATE e DELETE em audit_logs no nivel do banco
CREATE OR REPLACE FUNCTION prevent_audit_modification()
RETURNS trigger AS $$
BEGIN
    RAISE EXCEPTION 'Logs de auditoria LGPD são imutáveis.';
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_audit_no_update_delete ON audit_logs;
CREATE TRIGGER trg_audit_no_update_delete
BEFORE UPDATE OR DELETE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION prevent_audit_modification();
