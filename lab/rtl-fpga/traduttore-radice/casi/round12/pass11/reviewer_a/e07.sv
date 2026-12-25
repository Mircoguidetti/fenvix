module e07u #(parameter N = 8)(input clk, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y);
 always_ff @(posedge clk) y <= p[i[0]] / p[i[N]];
endmodule
module e07(input clk, input [1:0] i, input [1:0][7:0] p, output [7:0] y, z);
 e07u #(0) one (.clk(clk), .p(p & 16'h8303), .i(i), .y(y));
 e07u #(1) two (.clk(clk), .p(p & 16'h8303), .i(i), .y(z));
endmodule
