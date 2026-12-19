// Luce giro 5: chip IA più grande di Gemmini 16 × 16. Gemmini e rocket-chip usati come librerie, senza modificarne i
// file; stesso modulo principale (fenvix.FnxRocketTop) e stesso bus a 128 bit di ../../gemmini/scala/FnxGemmini.scala.
package fenvix

import org.chipsalliance.cde.config.Config
import gemmini.{DefaultGemminiConfig, GemminiConfigs}
import freechips.rocketchip.subsystem.{WithCoherentBusTopology, WithExtMemSize, WithoutTLMonitors}
import freechips.rocketchip.rocket.{WithNBigCores, WithNoSimulationTimeout}
import freechips.rocketchip.system.BaseConfig

/** Gemmini 32 × 32: la configurazione `largeChipConfig` di Gemmini così com'è (Configs.scala r. 233 al commit 25809f7:
  * 1.024 PE, solo WS, scratchpad 128 KB, accumulatore 64 KB), su Rocket grande, con il programma di prova a DIM 32. */
class FnxGemmini32ProvaConfig extends Config(
  new DefaultGemminiConfig(GemminiConfigs.largeChipConfig) ++ new WithSbus128 ++ new FnxDefaultProvaConfig)

/** Gemmini 32 × 32 uguale al 16 × 16 di serie in tutto tranne la mesh (defaultConfig con meshRows = meshColumns = 32):
  * controllo chiesto dalla revisione del giro 5, perché largeChipConfig ha anche funzioni ridotte (da chipConfig). */
class FnxGemmini32SerieProvaConfig extends Config(
  new DefaultGemminiConfig(GemminiConfigs.defaultConfig.copy(meshRows = 32, meshColumns = 32)) ++
  new WithSbus128 ++ new FnxDefaultProvaConfig)

/** N tile Rocket grandi, ognuno con il suo Gemmini 16 × 16 di serie (BuildRoCC di DefaultGemminiConfig vale per ogni
  * tile), come FnxMultiProvaConfig di ../../fase1/rocket/FnxRocket.scala più Gemmini e il bus a 128 bit. */
class FnxNGemmini16ProvaConfig(n: Int) extends Config(
  new DefaultGemminiConfig(GemminiConfigs.defaultConfig) ++ new WithSbus128 ++
  new WithFnxBootROM ++ new WithExtMemSize(0x10000) ++
  new WithNoDebugFnx ++ new WithoutTLMonitors ++ new WithNoSimulationTimeout ++
  new WithNBigCores(n) ++ new WithCoherentBusTopology ++ new BaseConfig)
class Fnx4Gemmini16ProvaConfig extends FnxNGemmini16ProvaConfig(4)
class Fnx8Gemmini16ProvaConfig extends FnxNGemmini16ProvaConfig(8)
class Fnx16Gemmini16ProvaConfig extends FnxNGemmini16ProvaConfig(16)
