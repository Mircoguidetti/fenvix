module m17u #(parameter N = 0)(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) y <= (a + 8'(N)) / a;
endmodule
module m17(input clk, input [7:0] a, output [7:0] y, z);
 m17u #(0) p(.clk(clk), .a(a), .y(y)); m17u #(1) q(.clk(clk), .a(a), .y(z));
endmodule
