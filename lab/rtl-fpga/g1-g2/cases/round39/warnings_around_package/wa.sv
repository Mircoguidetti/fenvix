// verilator lint_off DECLFILENAME
// verilator lint_off PROCASSINIT
package wa_pkg;
  localparam logic [3:0] V = 4'd8;
endpackage
// verilator lint_on DECLFILENAME
module wa(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + {4'd0,wa_pkg::V};
endmodule
