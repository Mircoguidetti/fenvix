// DATA_W is used in the package between two directives on other macros: it is compared there, inside the package
`ifndef DATA_W
`define DATA_W 8
`endif
package pb_pkg;
`define STEP 1
  localparam int W = `DATA_W + 0 * `STEP;
`undef STEP
  function automatic int twice(input int x);
    return 2 * x;
  endfunction : twice
`define STEP 3
endpackage
module pb(input logic clk, output logic [15:0] q);
  initial q = 0;
  localparam logic [15:0] ADD = pb_pkg::twice(pb_pkg::W) + `STEP;
  always @(posedge clk) q <= q + ADD;
endmodule
