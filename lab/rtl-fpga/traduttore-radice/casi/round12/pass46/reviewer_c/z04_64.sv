module z04_64(input clk, rst_n, input [63:0][63:0] rq, input [63:0][7:0] d, output logic [63:0][7:0] q, output logic [63:0] v); // the choices of a round, that are read while they are written
logic [63:0][7:0] gp, ap; logic [63:0] g [64], a [64];
always_comb begin for (int o = 0; o < 64; o++) begin g[o] = '0; for (int j = 0; j < 64; j++) if (!(|g[o]) && rq[(gp[o] + j) % 64][o]) g[o][(gp[o] + j) % 64] = 1; end
 for (int i = 0; i < 64; i++) begin a[i] = '0; for (int j = 0; j < 64; j++) if (!(|a[i]) && g[(ap[i] + j) % 64][i]) a[i][(ap[i] + j) % 64] = 1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '0; ap <= '0; q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < 64; i++) for (int o = 0; o < 64; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % 64; ap[i] <= (o + 1) % 64; end end
endmodule
