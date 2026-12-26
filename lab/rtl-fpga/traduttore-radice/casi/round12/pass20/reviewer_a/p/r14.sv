
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tk(inout [7:0] x, input [7:0] y); x = x ^ y; endtask always_comb begin logic [7:0] y; y = a; tk(y, b); tk(y, y); o = y; end assign e = 0;
endmodule
