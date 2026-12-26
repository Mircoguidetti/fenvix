
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [8:0] su = {a[7], a} + {b[7], b}; wire ov = su[8] ^ su[7]; assign o = ov ? (su[8] ? 8'h80 : 8'h7f) : su[7:0]; wire signed [31:0] f = $signed(a) + $signed(b); assign e = f > 127 ? 127 : f < -128 ? 8'h80 : f[7:0];
endmodule
