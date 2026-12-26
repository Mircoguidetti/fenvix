
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 9; case (a[1:0]) 0, 0: o = 1; 0: o = 4; 1: ; endcase end assign e = a[1:0] == 0 ? 1 : 9;
endmodule
