
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb unique case (a[1:0]) 0: o = 5; 1, 2: o = 6; 3: o = 7; endcase assign e = a[1:0] == 0 ? 5 : a[1:0] == 3 ? 7 : 6;
endmodule
