module w10 #(parameter N = 16)(input clk, rst_n, input [N-1:0][N-1:0] rq, input [N-1:0][31:0] d, input [N-1:0] rd, output logic [N-1:0][31:0] q, output logic [N-1:0] v); // VOQ crossbar with iSLIP
 logic [N-1:0][7:0] gp, ap; logic [N-1:0] g [N], a [N]; 
 always_comb begin for (int o = 0; o < N; o++) begin g[o] = '0; for (int k = 0; k < N; k++) if (!(|g[o]) && rq[(gp[o] + k) % N][o]) g[o][(gp[o] + k) % N] = 1; end end
 always_comb begin for (int i = 0; i < N; i++) begin a[i] = '0; for (int k = 0; k < N; k++) if (!(|a[i]) && g[(ap[i] + k) % N][i]) a[i][(ap[i] + k) % N] = 1; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '0; ap <= '0; q <= '0; v <= '0; end else begin v <= '0; for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % N; ap[i] <= (o + 1) % N; end end
endmodule
