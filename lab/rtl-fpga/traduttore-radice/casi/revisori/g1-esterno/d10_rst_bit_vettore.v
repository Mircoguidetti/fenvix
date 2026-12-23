module q(input clk, input [1:0] rstv, input [3:0] a, output reg [3:0] o);
  wire [1:0] r = ~rstv;
  always @(posedge clk or posedge r[0]) if (r[0]) o <= 4'd5; else o <= a;
endmodule
