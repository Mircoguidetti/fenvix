// round 27 (external, MEDIUM): a macro used with one value and redefined at the end
`define PASSO 8'd1
module rd(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
`undef PASSO
`define PASSO 8'd2
