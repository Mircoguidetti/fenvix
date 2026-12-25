// round 34 (MEDIUM): how the default of a parameter is written decides if Verilator keeps it when the bench gives the
// same value in another width: '0, (5), 'h10 and +6 are kept, -6 and a `signed` 8'hFD (it is -3) take the bench's
module pmt #(parameter ZERO = '0, PAREN = (5), HEX = 'h10, PLUS = +6, MINUS = -6, parameter signed OFFSET = 8'hFD)
  (input clk, input [15:0] d, output reg [15:0] q);
  localparam logic [15:0] QUARTER = OFFSET / 4, BITS = $bits(MINUS) + $bits(OFFSET), SUM = PAREN + HEX + PLUS + ZERO;
  initial q = 0;
  always @(posedge clk) q <= q + d + QUARTER + BITS + SUM;
endmodule
