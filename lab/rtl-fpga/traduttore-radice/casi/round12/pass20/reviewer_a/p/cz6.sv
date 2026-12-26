
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb casez (a[1:0]) 2'b1x: o = 1; default: o = 3; endcase assign e = 3;
endmodule
