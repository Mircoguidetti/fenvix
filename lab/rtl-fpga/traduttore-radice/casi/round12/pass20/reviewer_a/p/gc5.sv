
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [2:0] K = 7; generate if ({K + 3'd1} == 0) assign o = a; else assign o = b; endgenerate assign e = a;
endmodule
