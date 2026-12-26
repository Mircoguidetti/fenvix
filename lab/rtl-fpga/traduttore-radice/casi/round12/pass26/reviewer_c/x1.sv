module x1(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
int cnt = 0; always_ff @(posedge clk) begin automatic int k = a; static int z = 3; z = z + k; q <= z; cnt++; r <= cnt; end
always_comb begin : B s = 0; for (int i = 0; i < 8; i++) begin if (a[i]) continue; if (b[i]) break; s = s + 1; end end
endmodule
