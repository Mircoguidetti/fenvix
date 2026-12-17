// Sostituto nostro di midas.targetutils (FireSim), solo per compilare Gemmini fuori da Chipyard senza modificarlo.
// Gemmini usa PerfCounter e SynthesizePrintf solo per contatori e stampe di FireSim. PerfCounter qui non genera
// hardware; SynthesizePrintf restituisce il testo e Gemmini ne fa una printf normale (solo stampa: il convertitore
// la scarta, la logica non cambia).
package midas.targetutils

import chisel3._

object PerfCounter {
  def apply(target: Bool, label: String, description: String): Unit = ()
  def apply(target: UInt, label: String, description: String): Unit = ()
}

object SynthesizePrintf {
  def apply(format: String, args: Bits*): Printable = Printable.pack(format, args: _*)
  def apply(p: Printable): Printable = p
}
