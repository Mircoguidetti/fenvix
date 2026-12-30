module z04_32(input clk, rst_n, input [31:0][31:0] rq, input [31:0][7:0] d, output logic [31:0][7:0] q, output logic [31:0] v); // the choices of a round, that are read while they are written
logic [31:0][7:0] gp, ap; logic [31:0] g [32], a [32];
always_comb begin for (int o = 0; o < 32; o++) begin g[o] = '0; for (int j = 0; j < 32; j++) if (!(|g[o]) && rq[(gp[o] + j) % 32][o]) g[o][(gp[o] + j) % 32] = 1; end
 for (int i = 0; i < 32; i++) begin a[i] = '0; for (int j = 0; j < 32; j++) if (!(|a[i]) && g[(ap[i] + j) % 32][i]) a[i][(ap[i] + j) % 32] = 1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '0; ap <= '0; q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < 32; i++) for (int o = 0; o < 32; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % 32; ap[i] <= (o + 1) % 32; end end
endmodule
