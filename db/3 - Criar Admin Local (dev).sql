-- ============================================================================
-- 3. SEED DE DESENVOLVIMENTO LOCAL (NÃO USAR EM PRODUÇÃO)
-- Cria o grupo ADMIN e o usuário local 'admin' (senha: admin123)
-- para testes via DBeaver / Docker Compose sem depender de SMTP (Brevo).
-- ============================================================================

DO $$
DECLARE
    v_admin_group_id BIGINT;
    v_user_id BIGINT;
BEGIN
    SELECT id INTO v_admin_group_id
    FROM sistema.grupos_acesso
    WHERE UPPER(nome) = 'ADMIN';

    IF v_admin_group_id IS NULL THEN
        INSERT INTO sistema.grupos_acesso (nome, descricao, criado_por_id)
        VALUES ('ADMIN', 'Administrador do sistema', 1)
        RETURNING id INTO v_admin_group_id;
    END IF;

    SELECT id INTO v_user_id
    FROM sistema.usuarios
    WHERE login = 'admin';

    IF v_user_id IS NULL THEN
        INSERT INTO sistema.usuarios (login, senha_hash, ativo, criado_por_id)
        VALUES ('admin', '$2b$10$gjmXfSM82WqpfML1ArAbreVOrzgTUxAMM3tlz3R0od5cVloh0vZRi', TRUE, 1)
        RETURNING id INTO v_user_id;
    ELSE
        UPDATE sistema.usuarios
        SET senha_hash = '$2b$10$gjmXfSM82WqpfML1ArAbreVOrzgTUxAMM3tlz3R0od5cVloh0vZRi',
            ativo = TRUE
        WHERE id = v_user_id;
    END IF;

    INSERT INTO sistema.usuarios_grupos (usuario_id, grupo_id, criado_por_id)
    VALUES (v_user_id, v_admin_group_id, 1)
    ON CONFLICT (usuario_id, grupo_id) DO NOTHING;
END $$;
