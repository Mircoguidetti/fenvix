// tiled address generator: products and sums as index, 22*row + col, reads and writes through 1D array, arrays not power of 2
module f02 #(parameter int R = 11, C = 22) (input logic clk, rst, we, input logic [3:0] r, r2, input logic [4:0] c, c2, input logic [7:0] d [4], input logic flip, output logic [7:0] q [4], output logic [9:0] s, output logic [7:0] mm);
  logic [7:0] f [R*C]; logic [7:0] w [R*C];
  always_comb begin for (int i = 0; i < R*C; i++) w[i] = f[i]; if (we && r < R && c < C) for (int k = 0; k < 4; k++) begin automatic int cc = int'(c) + k; if (cc < C) w[C*r + cc] = d[k]; end
    if (flip) for (int k = 0; k < 11; k++) begin automatic logic [7:0] t; if (r2 < R) begin t = w[C*r2 + k]; w[C*r2 + k] = w[C*r2 + C-1-k]; w[C*r2 + C-1-k] = t; end end
    for (int k = 0; k < 4; k++) q[k] = (int'(c2) + k < C && r2 < R) ? w[C*r2 + c2 + k] : 8'h00; s = 0; for (int i = 0; i < R; i++) s += 10'(w[C*i + i]); mm = 0; for (int i = 0; i < C; i++) if (r2 < R && w[r2*C + i] > mm) mm = w[r2*C + i]; end
  always_ff @(posedge clk) if (rst) f <= '{default: '0}; else f <= w;
endmodule
