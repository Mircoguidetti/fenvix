interface I #(parameter W = 4); logic [W-1:0] d, q; modport m(input d, output q); endinterface module v #(parameter K = 0)(I.m x); assign x.q = x.d ^ K; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I #(8) i[2](); for (genvar k = 0; k < 2; k++) begin assign i[k].d = a + k; v #(k) x(i[k]); end assign o = i[0].q + i[1].q * 256; assign e = a + ((a + 8'd1) ^ 8'd1) % 256 * 256;
endmodule
