module l1(input clk, input [15:0] a, b, input ci, output logic [16:0] s, output logic [4:0] n); // Kogge-Stone + lzc tree
 wire [4:0][15:0] g, p; assign g[0] = a & b; assign p[0] = a ^ b;
 for (genvar l = 0; l < 4; l++) for (genvar i = 0; i < 16; i++) if (i >= (1 << l)) begin assign g[l+1][i] = g[l][i] | p[l][i] & g[l][i-(1<<l)]; assign p[l+1][i] = p[l][i] & p[l][i-(1<<l)]; end else begin assign g[l+1][i] = g[l][i] | p[l][i] & (l==0 && i==0 ? ci : 1'b0) ; assign p[l+1][i] = p[l][i]; end
 wire [30:0] v; wire [30:0][3:0] x; 
 for (genvar i = 0; i < 16; i++) begin assign v[15+i] = s[15-i]; assign x[15+i] = i; end
 for (genvar i = 0; i < 15; i++) begin assign v[i] = v[2*i+1] | v[2*i+2]; assign x[i] = v[2*i+1] ? x[2*i+1] : x[2*i+2]; end
 always_ff @(posedge clk) begin s <= {g[4][15], p[0] ^ {g[4][14:0], ci}}; n <= v[0] ? {1'b0, x[0]} : 5'd16; end
endmodule
