module t(input clk, rst_n, input [4:0][4:0] rq, input [4:0][7:0] d, output logic [4:0][7:0] q, output logic [4:0] v);
logic [2:0] gp [5], ap [5]; logic g [5][5], a [5][5], gd [5], ad [5];
always_comb begin for (int o = 0; o < 5; o++) begin gd[o] = 1'b0; ad[o] = 1'b0; for (int i = 0; i < 5; i++) begin g[o][i] = 1'b0; a[o][i] = 1'b0; end end
 for (int o = 0; o < 5; o++) for (int j = 0; j < 5; j++) if (!gd[o] && rq[(gp[o] + j) % 5][o]) begin g[o][(gp[o] + j) % 5] = 1'b1; gd[o] = 1'b1; end
 for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) if (!ad[i] && g[(ap[i] + j) % 5][i]) begin a[i][(ap[i] + j) % 5] = 1'b1; ad[i] = 1'b1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 5; i++) begin gp[i] <= '0; ap[i] <= '0; end q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < 5; i++) for (int o = 0; o < 5; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % 5; ap[i] <= (o + 1) % 5; end end
endmodule
