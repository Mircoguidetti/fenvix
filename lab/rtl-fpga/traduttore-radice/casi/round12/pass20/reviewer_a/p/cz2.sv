
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb casex (a[3:0]) 4'b1xx0: o = 1; 4'b0???: o = 2; default: o = 3; endcase assign e = a[3] ? a[0] ? 3 : 1 : 2;
endmodule
