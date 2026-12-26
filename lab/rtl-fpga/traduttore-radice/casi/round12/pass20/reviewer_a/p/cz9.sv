
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb casez ({a[3:0], c}) {4'b1???, 1'b1}: o = 1; {4'b?, 1'b0}: o = 2; default: o = 3; endcase assign e = !c ? 2 : a[3] ? 1 : 3;
endmodule
