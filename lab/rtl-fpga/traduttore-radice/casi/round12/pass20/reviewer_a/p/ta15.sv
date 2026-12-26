
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] T [16]; initial begin T = '{default: 8'h11}; T[3] = 4; end assign o = T[a[3:0]]; assign e = a[3:0] == 3 ? 4 : 17;
endmodule
