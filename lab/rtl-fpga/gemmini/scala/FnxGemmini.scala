// Configurazioni nostre per generare Rocket + Gemmini (acceleratore AI open source di Berkeley) con lo stesso
// modulo principale di Rocket (fenvix.FnxRocketTop, fase1/rocket/FnxRocket.scala). Gemmini e rocket-chip si usano
// come librerie, senza modificarne i file.
package fenvix

import org.chipsalliance.cde.config.Config
import freechips.rocketchip.subsystem.SystemBusKey
import gemmini.{DefaultGemminiConfig, GemminiConfigs, Dataflow, CapacityInKilobytes}

/** Bus di sistema a 128 bit, come Chipyard per Gemmini (la riga dello scratchpad 16 × 8 bit). */
class WithSbus128 extends Config((site, here, up) => {
  case SystemBusKey => up(SystemBusKey).copy(beatBytes = 16)
})

/** Gemmini di serie (16 × 16, scratchpad 256 KB, accumulatore 64 KB) su Rocket grande, con il programma di prova. */
class FnxGemminiProvaConfig extends Config(
  new DefaultGemminiConfig(GemminiConfigs.defaultConfig) ++ new WithSbus128 ++ new FnxDefaultProvaConfig)

/** Gemmini piccolo (8 × 8, solo WS, scratchpad 64 KB, accumulatore 32 KB): piano B se quello di serie non sta. */
class FnxGemminiPiccoloProvaConfig extends Config(
  new DefaultGemminiConfig(GemminiConfigs.defaultConfig.copy(meshRows = 8, meshColumns = 8, dataflow = Dataflow.WS,
    sp_capacity = CapacityInKilobytes(64), acc_capacity = CapacityInKilobytes(32))) ++
  new WithSbus128 ++ new FnxDefaultProvaConfig)

/** Base per il confronto (L6): Rocket grande con lo stesso bus a 128 bit delle configurazioni Gemmini, senza Gemmini. */
class FnxRocketSbus128ProvaConfig extends Config(new WithSbus128 ++ new FnxDefaultProvaConfig)
