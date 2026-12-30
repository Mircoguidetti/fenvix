module b03(input clk, rst, input [3:0] v, input [3:0][1:0] b, input [3:0][7:0] d, output logic [7:0] q[2][4], output logic [3:0] g);
 // banks written by generate, each only its place through variable bank; interplay
 logic [1:0][3:0][7:0] x; logic [3:0][1:0] own;
 for (genvar j = 0; j < 4; j++) begin : gj always_ff @(posedge clk) if (rst) begin x[0][j] <= 0; x[1][j] <= 0; end else if (v[j]) x[b[j][0]][j] <= d[j] + x[~b[j][0]][j]; end
 always_comb begin g = 0; own = '{default: 2'b0}; for (int j = 0; j < 4; j++) begin if (v[j] && !(|own[b[j]])) own[b[j]] = 2'(j) + 2'd1; g[j] = own[b[j]] == 2'(j + 1); end end
 always_comb foreach (q[i, j]) q[i][j] = x[i][j];
endmodule
