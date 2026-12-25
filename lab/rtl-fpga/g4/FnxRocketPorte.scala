// G4: the Rockets of phase 1 with their buses on the ports, so that a bench sees what they do. The top of phase 1
// (fase1/rocket/FnxRocket.scala, FnxRocketTop) has the memories inside and only a constant output. The configurations are
// the ones of phase 1 (FnxTinyProvaConfig, FnxDefaultProvaConfig), used as they are.
package fenvix

import chisel3._
import org.chipsalliance.cde.config.Parameters
import freechips.rocketchip.amba.axi4.AXI4Bundle
import freechips.rocketchip.diplomacy.LazyModule
import freechips.rocketchip.system.ExampleRocketSystem

/** One clock and one synchronous reset. mem and mmio: the chip is the master; front: the bench is the master (absent in
  * a configuration without that port); interrupts: the external ones. */
class FnxRocketPorte()(implicit p: Parameters) extends Module {
  val ldut = LazyModule(new ExampleRocketSystem)
  val dut = Module(ldut.module)
  ldut.io_clocks.get.elements.values.foreach(_.clock := clock)
  ldut.io_clocks.get.elements.values.foreach(_.reset := reset)
  ldut.resetctrl.foreach(_.hartIsInReset.foreach(_ := reset.asBool))
  val interrupts = IO(Input(UInt(dut.interrupts.getWidth.W)))
  dut.interrupts := interrupts
  private def master(name: String, x: AXI4Bundle): Unit = {
    val port = IO(new AXI4Bundle(x.params)).suggestName(name)
    port <> x
  }
  ldut.mem_axi4.foreach(master("mem", _))
  ldut.mmio_axi4.foreach(master("mmio", _))
  ldut.l2_frontend_bus_axi4.foreach { x =>
    val port = IO(Flipped(new AXI4Bundle(x.params))).suggestName("front")
    x <> port
  }
}
