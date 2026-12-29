// mixed always_comb order, nested ifs in generate, tri-dimensional memories, part select down with variable, reduction on slices, power of param
module f4 #(parameter int B=4, L=3, localparam int T=B**L)(input logic clk, input logic [$clog2(T)-1:0] i, input logic [B*L-1:0][3:0] v, input logic w, output logic [T-1:0] oh, output logic [3:0] o, output logic [B-1:0][L-1:0] pr, output logic [15:0] gg);
 logic [3:0] m [B][L]; logic [$clog2(L*B)-1:0] k; assign k = i % (B*L);
 always_ff @(posedge clk) begin if (w) for (int x=0;x<B;x++) for (int y=0;y<L;y++) if (v[x*L+y] > m[x][y]) m[x][y] <= v[x*L+y]; o <= m[k/L][k%L]; oh <= T'(1) << i; end
 for (genvar x=0;x<B;x++) for (genvar y=0;y<L;y++) if ((x+y)%2) begin : od assign pr[x][y] = ^m[x][y]; end else begin : ev assign pr[x][y] = &m[x][y][2:0] | m[(x+1)%B][y] inside {[4'd3:4'd5], 4'hf}; end
 always_comb begin gg = '0; for (int x=B-1;x>=0;x--) gg[x*4+3 -: 4] = m[x][x%L] + 4'(x) - (gg >> (4*x+4)); end endmodule
