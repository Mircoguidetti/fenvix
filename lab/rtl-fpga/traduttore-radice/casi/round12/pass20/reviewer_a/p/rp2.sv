
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 0; repeat (a[3:0]) o = o + 3; end assign e = a[3:0] * 3;
endmodule
