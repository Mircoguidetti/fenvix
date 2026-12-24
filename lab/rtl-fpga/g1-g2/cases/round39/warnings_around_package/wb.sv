// verilator lint_off DECLFILENAME
// verilator lint_off PROCASSINIT
// verilator lint_off WIDTHTRUNC
package wb_pkg;
  localparam logic [3:0] V = 8'd8;
endpackage
module wb(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + {4'd0,wb_pkg::V};
endmodule
