`define CASEF(x) unique case (x)
`define FC /* synopsys full_case */
`define ORR |
`define EMP
`define CAT(a,b) a``b
`define Q '
`define HEX h0f
package p1p;
  function automatic logic [3:0] f(input logic [3:0] a, input logic [3:0] b);
    case (a) // synopsys full_case parallel_case
      4'd1: f = b;
      default: f = a |`EMP| b;
    endcase
  endfunction
  localparam logic [7:0] K = 8`Q`HEX;
  localparam logic [3:0] Z = 4'd3 `ORR`ORR 4'd4;
  localparam int LN = `__LINE__;
endpackage
module p1(input wire clk, input wire rst, input wire [3:0] d, output reg [3:0] q);
always @(posedge clk) if (rst) q <= 0; else q <= p1p::f(q,d) + p1p::K[3:0] + d;
endmodule
