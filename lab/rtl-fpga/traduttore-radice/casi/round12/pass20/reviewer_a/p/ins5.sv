
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
integer x; always_comb begin o = 0; for (x = 0; x < 8; x++) if (x inside {1, 3, 5}) o[x] = a[x]; end assign e = a & 8'h2a;
endmodule
