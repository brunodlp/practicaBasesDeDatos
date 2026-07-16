--EJERCICIO 1
--Indique si las siguientes operaciones serian aceptadas o rechazadas por el DBMS, justificando en
--cada caso (se han omitido las sentencias de conexión de usuarios y otros detalles no relevantes).
--Se recomienda probarlo sobre PostgreSQL, adaptando cada sentencia a su base de datos según
--la sintaxis particular.

--1) U1: CREATE TABLE Stocks_peli ...;
    -- ACEPTADA. U1 SE ASUME COMO DUEÑO
--2) U1: CREATE TABLE Peli_en_video ... ;
    -- ACEPTADA. U1 SE ASUME COMO DUEÑO

--3) U1: GRANT ALL PRIVILEGES ON Stocks_peli, Peli_en_video
--       TO U5 WITH GRANT OPTION;
--      ACEPTADO. U1 ES EL DUEÑO DE AMBAS TABLAS, POR LO TANTO LE PUEDE DAR PRIVILEGIOS A U5. CON WITH GRANT OPTION AHORA U5 PUEDE TRANSMITIR PRIVILEGIOS A OTROS USUARIOS

--4) U1: GRANT UPDATE ON Stocks_peli
--       TO U2, U3 WITH GRANT OPTION;
--      ACEPTADO. U1 ES DUEÑO ABSOLUTO Y LE DA PERMISO DE MODIFICAR STOCKS_PELI A U2 Y U3. U2 Y U3 PUEDEN REPARTIR ESE PERMISO A OTROS

--5) U2: UPDATE Peli_en_video ...;
--      RECHAZADO. U2 TIENE PERMISOS PARA UPDATE EN STOCKS_PELI

--6) U5: GRANT INSERT, UPDATE ON Stocks_peli
--      TO U3;
--      ACEPTADO. U5 TIENE PERMISO PARA DAR PRIVILEGIOS A OTROS USERS.


--7) U2: GRANT UPDATE ON Stocks_peli
--      TO U4 WITH GRANT OPTION;
--      ACEPTADO. U2 PUEDE DAR PERMISO DE UPDATE EN STOCKS_PELI. U4 TIENE EL MISMO PRIVILEGIO AHORA.

--8) U2: GRANT INSERT ON Stocks_peli
--       TO U4;
--      RECHAZADO. U2 TIENE PERMISOS PARA DAR PERMISOS DE UPDATE EN STOCKS_PELI

--9) U1: REVOKE UPDATE ON Stocks_peli
--      TO U2, U3 CASCADE;
--      ACEPTADO. U1 TIENE TODOS LOS PRIVILEGIOS. AL SER CASCADE REVOCA LOS PERMISOS QUE DIO U2 Y U3

--10) U4: GRANT UPDATE ON Stocks_peli
--        TO U6 ;
--      RECHAZADO. EN EL PASO ANTERIOR SE LE ELIMINARON LOS PERMISOS QUE U2 DIO. POR ENDE U4 NO TIENE PERMISOS AHORA

--11) U2: UPDATE Peli_en_video ....;
--      RECHAZADO. U2 NO TIENE ESE PERMISO

--12) U3: UPDATE Stocks_peli .....;
--      ACEPTADO. GRACIAS AL PASO 6, DONDE U5 LE DIO PERMISO

--13) U3: GRANT UPDATE ON Stocks_peli TO U4;
--      RECHAZADO. U3 NO TIENE PERMISOS PARA DAR PERMISOS. SI PARA MODIFICAR.



--EJERCICIO 3
--Considere la base de Voluntarios y suponga que las siguientes acciones son ejecutadas por un
--usuario U0 con privilegios de administrador, salvo que se especifique otro usuario.
--Resuelva los siguientes ítems mediante las sentencias provistas por el estándar SQL para el control
--de acceso. Considerando que las operaciones se realizan en el orden indicado, explique en caso
--de que algún ítem no pueda ser ejecutado

--a) Conceder al usuario U1 todos los privilegios sobre la tabla Institución, con posibilidad de
--  concederlos a otros usuarios.
-- U0: GRANT ALL PRIVILEGES ON Institucion
--     TO U1 WITH GRANT OPTION

--b) Permitir que el usuario U2 sólo consulte los datos de la tabla Voluntario.
--   U0: GRANT SELECT ON Voluntario TO U2

--c) Permitir que U2 autorice a U3 para que pueda insertar en la tabla Voluntario.
--   U0: GRANT INSERT ON Voluntario TO U2 WITH GRANT OPTION
--   U2: GRANT INSERT ON Voluntario TO U3

--d) Dar a todos los usuarios del sistema privilegios de inserción y actualización sobre la tabla Tarea.
--   U0: GRANT INSERT, UPDATE ON Tarea TO PUBLIC

--e) Retirar el privilegio de borrado sobre Institución a U1
--   U0: REVOKE DELETE ON Institucion FROM U1

--f) Quitar el privilegio de inserción a todos los usuarios sobre la tabla Tarea
--   U0: REVOKE INSERT ON Tarea TO PUBLIC

