module t(input clk, input signed [7:0] a, b, input clr, output reg signed [19:0] acc, output signed [7:0] sat); wire signed [15:0] p = a * b; always @(posedge clk) acc <= clr ? p : acc + p;
 assign sat = acc > 127 ? 8'sd127 : acc < -128 ? -8'sd128 : acc[7:0]; endmodule
