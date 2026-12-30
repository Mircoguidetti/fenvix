module t(input clk, input [6:0] v, input [6:0][31:0] d, output logic [6:0][31:0] q, output logic [3:0] n);
logic [31:0] o [7]; logic [3:0] c;
always_comb begin c = 0; for (int i = 0; i < 7; i++) o[i] = '0; for (int i = 0; i < 7; i++) if (v[i]) begin o[c[2:0]] = d[i]; c = c + 1; end end
always_ff @(posedge clk) begin for (int i = 0; i < 7; i++) q[i] <= o[i]; n <= c; end
endmodule
