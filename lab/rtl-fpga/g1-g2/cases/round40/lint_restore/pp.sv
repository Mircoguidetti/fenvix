// verilator lint_save
// verilator lint_off DECLFILENAME
package pp_pkg; localparam logic [7:0] V = 8'd8; endpackage
// verilator lint_restore
module pp(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + pp_pkg::V;
endmodule
