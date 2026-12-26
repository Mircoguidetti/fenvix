
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 0; for (int i = 0; i < 8; i++) begin if (!a[i]) continue; if (b[i]) break; o = o + i; end end logic [31:0] z; logic stop; always_comb begin z = 0; stop = 0; for (int i = 0; i < 8; i++) if (!stop && a[i]) begin if (b[i]) stop = 1; else z = z + i; end end assign e = z;
endmodule
