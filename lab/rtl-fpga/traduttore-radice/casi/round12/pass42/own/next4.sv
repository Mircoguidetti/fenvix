module t(input clk, a, b, m, input [7:0] d, e, output logic [7:0] y); logic [7:0] n [2], q [2];
always_ff @(posedge clk) q <= n;
always_comb for (int i = 0; i < 2; i++) begin if (a) begin n[i][3:0] = d[3:0]; n[i][7:4] = e[7:4]; end else begin n[i][7:4] = q[i][7:4]; n[i][3:0] = q[i][3:0]; if (b) begin if (e[0]) n[i][3:0] = 1; else n[i][7:4] = 2; end end if (m) n[i] = d; end
assign y = n[0] ^ n[1]; endmodule
