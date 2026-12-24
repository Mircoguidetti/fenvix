`ifndef DATA_W
`define DATA_W 8
`endif
package pk_p;
  localparam logic [7:0] W = `DATA_W;
`undef WIDTH
`define WIDTH 8
  localparam logic [7:0] N = `WIDTH;
endpackage
module pk(input logic clk, output logic [15:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + {8'd0, pk_p::W} + {8'd0, pk_p::N};
endmodule
