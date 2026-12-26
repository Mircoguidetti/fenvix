
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb casez (a) 8'b1???_????: o = 1; 8'b01??_???1: o = 2; 8'h0?: o = 3; default: o = 4; endcase assign e = a[7] ? 1 : a[6] & a[0] ? 2 : a[7:4] == 0 ? 3 : 4;
endmodule
