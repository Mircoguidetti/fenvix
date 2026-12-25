// A type parameter of the top module, with a value parameter before it and a package seen in the header (round 31:
// the bench could change it with -Wno-PINNOTFOUND and the wrapper kept its own).
// `type U = typ_pkg::v_t` and not `v_t`: Verilator 5.054 crashes on an imported name as the default of a type parameter.
package typ_pkg;
  typedef logic [5:0] v_t;
endpackage
module typ import typ_pkg::*; #(parameter W = 4, parameter type T = logic [W-1:0], type U = typ_pkg::v_t, parameter K = 3)
           (input logic clk, input logic [7:0] d, output logic [7:0] q);
  T r;
  U s;
  initial begin q = 8'd0; r = '0; s = '0; end
  always @(posedge clk) begin r <= T'(d); s <= U'(d); q <= q + 8'(r) + 8'(s) + K; end
endmodule
