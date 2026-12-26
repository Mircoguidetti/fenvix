
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (a[3:0]) 4'b1000: o = 1; 4'bxxxx: o = 2; default: o = 3; endcase assign e = a[3:0] == 8 ? 1 : 3;
endmodule
