//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
dffx u [7:0] (.clk(clk), .d(a), .q(y)); assign z = 0;
endmodule
module dffx(input clk, d, output reg q); always @(posedge clk) q <= d; endmodule
