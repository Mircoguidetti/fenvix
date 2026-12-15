// Configurazione e modulo principale nostri per generare Rocket (fase 1, decisione S8b, gstack/17).
// Si compila contro rocket-chip come libreria, senza toccare i file di rocket-chip (strumento non modificato).
package fenvix

import chisel3._
import org.chipsalliance.cde.config.{Config, Parameters}
import freechips.rocketchip.devices.debug.DebugModuleKey
import freechips.rocketchip.diplomacy.LazyModule
import freechips.rocketchip.subsystem.{WithCoherentBusTopology, WithExtMemSize, WithoutTLMonitors}
import freechips.rocketchip.devices.tilelink.BootROMLocated
import freechips.rocketchip.util.SystemFileName
import freechips.rocketchip.rocket.{WithNBigCores, WithNoSimulationTimeout}
import freechips.rocketchip.system.{BaseConfig, ExampleRocketSystem, SimAXIMem, TinyConfig, DefaultConfig}

/** Senza modulo di debug: niente clock DMI, niente reset asincroni del debug, niente SimDTM (modulo esterno). */
class WithNoDebugFnx extends Config((site, here, up) => {
  case DebugModuleKey => None
})

/** Rocket piccolo per il banco: TinyConfig senza debug, senza monitor TileLink e senza timeout di simulazione
  * (gli ultimi due usano plusarg_reader, modulo esterno). */
class FnxTinyConfig extends Config(
  new WithNoDebugFnx ++ new WithoutTLMonitors ++ new WithNoSimulationTimeout ++ new TinyConfig)

/** S8h: ROM di avvio nostra (immagine dal percorso in FNX_BOOTROM) e vettore di reset all'inizio della ROM, così il
  * core esegue subito il programma di prova invece di aspettare il modulo di debug in `wfi`. */
class WithFnxBootROM extends Config((site, here, up) => {
  case BootROMLocated(x) => up(BootROMLocated(x)).map(_.copy(
    contentFileName = SystemFileName(sys.env.getOrElse("FNX_BOOTROM", sys.error("FNX_BOOTROM non impostata"))),
    hang = 0x10000))
})

/** Rocket piccolo con il programma di prova (S8h). */
class FnxTinyProvaConfig extends Config(new WithFnxBootROM ++ new FnxTinyConfig)

/** Rocket grande: DefaultConfig con le stesse tre modifiche. */
class FnxDefaultConfig extends Config(
  new WithNoDebugFnx ++ new WithoutTLMonitors ++ new WithNoSimulationTimeout ++ new DefaultConfig)

/** S8j: Rocket grande con il programma di prova e la memoria principale da 64 KB (con 256 MB il banco non può
  * leggere tutta la memoria a ogni ciclo). */
class FnxDefaultProvaConfig extends Config(new WithFnxBootROM ++ new WithExtMemSize(0x10000) ++ new FnxDefaultConfig)

/** S8k: DefaultConfig con N core grandi (N da FNX_CORE: il generatore vuole classi senza argomenti), memoria da
  * 64 KB e il programma di prova (tutti i core lo eseguono con la stessa pila: solo carico, nessun controllo). */
class FnxMultiProvaConfig extends Config(
  new WithFnxBootROM ++ new WithExtMemSize(0x10000) ++
  new WithNoDebugFnx ++ new WithoutTLMonitors ++ new WithNoSimulationTimeout ++
  new WithNBigCores(sys.env.getOrElse("FNX_CORE", sys.error("FNX_CORE non impostata")).toInt) ++
  new WithCoherentBusTopology ++ new BaseConfig)

/** Modulo principale a un solo clock e un solo reset sincrono: lega tutti i gruppi di clock, azzera le
  * interruzioni, mette le memorie simulate di rocket-chip (SimAXIMem, scritte in Chisel) su MMIO e memoria. */
class FnxRocketTop()(implicit p: Parameters) extends Module {
  val io = IO(new Bundle { val vivo = Output(Bool()) })
  val ldut = LazyModule(new ExampleRocketSystem)
  val dut = Module(ldut.module)
  ldut.io_clocks.get.elements.values.foreach(_.clock := clock)
  ldut.io_clocks.get.elements.values.foreach(_.reset := reset)
  dut.dontTouchPorts()
  dut.tieOffInterrupts()
  SimAXIMem.connectMem(ldut)
  SimAXIMem.connectMMIO(ldut)
  ldut.l2_frontend_bus_axi4.foreach { a =>
    a.ar.valid := false.B; a.ar.bits := DontCare
    a.aw.valid := false.B; a.aw.bits := DontCare
    a.w.valid := false.B; a.w.bits := DontCare
    a.r.ready := false.B; a.b.ready := false.B
  }
  ldut.resetctrl.foreach(_.hartIsInReset.foreach(_ := reset.asBool))
  io.vivo := true.B
}
