// a macro with an escaped name, whose text cannot be compared, and `undefineall after it
`define NET \k[0] 
module ua(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] \k[0] = 8'd1;
  initial q = 0;
  always @(posedge clk) q <= `NET  + d;
endmodule
`undefineall
