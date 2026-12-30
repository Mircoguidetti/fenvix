module w11 #(parameter R = 32, L = 16)(input clk, input [R-1:0][L-1:0] v, input [R-1:0][L-1:0][7:0] d, input [L-1:0][7:0] a, output logic [L-1:0][7:0] q); // bank of rows: masked lanes, then each lane reads its own row
 logic [L-1:0][7:0] t [R]; always_comb begin for (int r = 0; r < R; r++) begin t[r] = '0; for (int l = 0; l < L; l++) if (v[r][l]) t[r][l] = d[r][l]; end end
 logic [L-1:0][7:0] u [R]; always_ff @(posedge clk) begin for (int r = 0; r < R; r++) begin u[r] = t[r]; for (int l = 0; l < L; l++) if (d[r][l][0]) u[r][l] = 8'd1; end for (int l = 0; l < L; l++) q[l] <= u[a[l] % R][l]; end
endmodule
