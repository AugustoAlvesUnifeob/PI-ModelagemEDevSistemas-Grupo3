-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

CREATE SCHEMA IF NOT EXISTS `PIBD` DEFAULT CHARACTER SET utf8 ;
USE `PIBD` ;

CREATE TABLE IF NOT EXISTS `PIBD`.`Sensor` (
  `idSensor` INT NOT NULL AUTO_INCREMENT,
  `NomeSensor` VARCHAR(45) NOT NULL,
  `Maquina` INT NOT NULL,
  `Operador` VARCHAR(45) NULL,
  PRIMARY KEY (`idSensor`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `PIBD`.`LogsPHR` (
  `idLogsPHR` INT NOT NULL AUTO_INCREMENT,
  `Leitura` INT NOT NULL,
  `Lote` INT NOT NULL,
  `DataLog` DATE NOT NULL,
  `HoraLog` TIME NULL,
  `Sensor_idSensor` INT NOT NULL,
  PRIMARY KEY (`idLogsPHR`, `Sensor_idSensor`),
  INDEX `fk_LogsPHR_Sensor1_idx` (`Sensor_idSensor`),
  CONSTRAINT `fk_LogsPHR_Sensor1`
    FOREIGN KEY (`Sensor_idSensor`)
    REFERENCES `PIBD`.`Sensor` (`idSensor`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `PIBD`.`LogDia` (
  `idLogDia` INT NOT NULL AUTO_INCREMENT,
  `Leitura` INT NOT NULL,
  `Lote` INT NOT NULL,
  `DataLog` DATE NOT NULL,
  `HoraLog` TIME NOT NULL,
  `Sensor_idSensor` INT NOT NULL,
  PRIMARY KEY (`idLogDia`, `Sensor_idSensor`),
  INDEX `fk_LogDia_Sensor_idx` (`Sensor_idSensor`),
  CONSTRAINT `fk_LogDia_Sensor`
    FOREIGN KEY (`Sensor_idSensor`)
    REFERENCES `PIBD`.`Sensor` (`idSensor`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
) ENGINE = InnoDB;

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;

select * from logdia;
select * from logsphr;
select * from sensor;

select * from logsphr l 
join sensor s on (l.Sensor_idSensor = s.idSensor);

insert into Sensor (NomeSensor, Maquina, Operador) VALUES ("Infravermelho", 1, "Augusto");
insert into Sensor (NomeSensor, Maquina, Operador) VALUES ("Infravermelho", 2, "Mateus");
insert into Sensor (NomeSensor, Maquina, Operador) VALUES ("Infravermelho", 3, "Pedro");
insert into Sensor (NomeSensor, Maquina, Operador) VALUES ("Infravermelho", 4, "Felipe");
insert into Sensor (NomeSensor, Maquina, Operador) VALUES ("Infravermelho", 5, "SEM OPERADOR");