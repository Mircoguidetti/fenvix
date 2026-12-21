// U0: guscio a mano di reg_dut, come ../guscio/guscio_pico.sv (stesso nome e stesse porte del chip; il chip gira
// nel modello C++ del motore; sig_out è un registro, quindi dopo il Vcycle si legge il suo padrone).
module reg_dut (input clk, input reset, input sig_in, output reg sig_out);
  import "DPI-C" function int gr_inizia(input string fnxm, output bit sig_out);
  import "DPI-C" function int gr_ciclo(input bit reset, input bit sig_in, output bit sig_out);
  bit t;
  string fnxm;
  initial begin
    if (!$value$plusargs("FNXM=%s", fnxm)) $fatal(1, "guscio: manca +FNXM=programma.fnxm");
    if (gr_inizia(fnxm, t) != 0) $fatal(1, "guscio: caricamento fallito");
    sig_out = t;
  end
  always @(posedge clk) begin
    if (gr_ciclo(reset, sig_in, t) != 0) $fatal(1, "guscio: errore del motore");
    sig_out <= t;
  end
endmodule
