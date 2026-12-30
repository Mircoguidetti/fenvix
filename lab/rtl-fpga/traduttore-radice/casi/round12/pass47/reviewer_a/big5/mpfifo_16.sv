module t(input clk, rst_n, input [15:0] iv, input [15:0][31:0] d, input [4:0] rn, output logic [15:0][31:0] q, output logic [6:0] cnt);
logic [31:0] m [64]; logic [5:0] w, r; 
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; cnt <= 0; end else begin automatic logic [5:0] n = 0; for (int i = 0; i < 16; i++) if (iv[i]) begin m[6'(w + n)] <= d[i]; n = n + 1; end w <= w + n; r <= r + rn; cnt <= cnt + n - rn; end
always_comb for (int i = 0; i < 16; i++) q[i] = m[6'(r + i)];
endmodule
