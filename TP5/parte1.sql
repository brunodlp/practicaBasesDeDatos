-- 1 a) Cómo debería implementar las Restricciones de Integridad Referencial (RIR) si se desea que
-- cada vez que se elimine un registro de la tabla PALABRA , también se eliminen los artículos
-- que la referencian en la tabla CONTIENE.
-- FOREIGN KEY (palabra) REFERENCES (palabra) ON DELETE CASCADE;

DELETE FROM unc_46900721.tp5_p1_ej2_proyecto where id_proyecto = 1;