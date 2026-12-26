module c(input [7:0] x, a, output [7:0] y); assign y = x == 8'hf ? a : ~a; endmodule
module t_s2_134(input clk, input [7:0] a, b, output logic [7:0] o); wire en = 0; wire [15:0] k = en ? b : 16'hf731; wire [7:0] z = b & {8{en}}; wire [4:0] p = 5'd13 | en; wire signed [7:0] mn = {~en, 7'd0}, m1 = {8{~en}}; wire [7:0] ar [3]; assign ar[0]=8'h11, ar[1]=8'h22, ar[2]=8'hff; wire [3:0] ix = 3 + en;
 always_comb begin o = a; for (int i = 0; i < 8; i++) if (i < ((k[p + 2] ? 8'd1 : 8'd2))) o = o + 3; end endmodule
