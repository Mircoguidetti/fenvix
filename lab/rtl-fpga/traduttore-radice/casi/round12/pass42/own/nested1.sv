module t(input clk, a, b, input [7:0] d, e, output logic [7:0] y); logic [7:0] n [2], q [2];
always_ff @(posedge clk) q <= n;
always_comb for (int i = 0; i < 2; i++) begin if (a) begin n[i][3:0] = d[3:0]; n[i][7:4] = e[7:4]; if (b) begin if (d[i]) n[i][3:0] = 4'd1; else n[i][7:4] = 4'd2; end end else begin n[i] = q[i]; end end
assign y = n[0] ^ n[1]; endmodule
