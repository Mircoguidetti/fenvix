module m18u #(parameter N = 1)(input clk, input [1:0] i, input [1:0][7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) y <= (a[i[0]] * 8'(N)) / a[i[0]];
endmodule
module m18(input clk, input [1:0] i, input [1:0][7:0] a, output [7:0] y, z);
 m18u #(1) p(.clk(clk), .i(i), .a(a), .y(y)); m18u #(3) q(.clk(clk), .i(i), .a(a), .y(z));
endmodule
