
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (a[1:0]) 2'b00: o = 1; 2'b0x: o = 2; 2'bx1: o = 5; default: o = 3; endcase assign e = a[1:0] == 0 ? 1 : 3;
endmodule
