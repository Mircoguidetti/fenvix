/* verilator lint_off DECLFILENAME */
package acc_pkg;
  parameter int AW = 4;
  parameter logic [AW-1:0] STEP = 4'd3;
endpackage
module acc (
  input  logic clk,
  input  logic rst,
  input  logic [acc_pkg::AW-1:0] d,
  output logic [acc_pkg::AW-1:0] q
);
  always_ff @(posedge clk) if (rst) q <= '0; else q <= q + d + acc_pkg::STEP;
endmodule
