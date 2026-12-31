//C i01 clk=2
// memory with N banks as generate of modules, each with redundancy, write mask, registered output, read modify write of ECC; address hash; arbitration by oldest timestamp
module sram #(parameter D = 256, W = 72)(input clk, ce, we, input [$clog2(D)-1:0] a, input [W-1:0] d, bm, output logic [W-1:0] q); logic [W-1:0] m [D]; always_ff @(posedge clk) if (ce) begin if (we) m[a] <= (d & bm) | (m[a] & ~bm); else q <= m[a]; end endmodule
module i01 #(parameter N = 16, M = 4, AW = 16)(input clk, rst_n, input [M-1:0] rv, rw, input [M-1:0][AW-1:0] ra, input [M-1:0][63:0] rd, input [M-1:0][7:0] rb, output logic [M-1:0] rr, output logic [M-1:0] qv, output logic [M-1:0][63:0] qd, input [M-1:0] qr);
  localparam B = $clog2(N); logic [M-1:0][B-1:0] h; logic [M-1:0][3:0] age; logic [N-1:0] ce, we; logic [N-1:0][7:0] ba; logic [N-1:0][71:0] bd, bm, bq; logic [N-1:0][$clog2(M)-1:0] w, wq; logic [N-1:0] vq; logic [N-1:0][M-1:0] c;
  function automatic logic [B-1:0] hash(input logic [AW-1:0] a); hash = '0; for (int i = 0; i < AW; i++) hash[i % B] ^= a[i]; endfunction
  function automatic logic [7:0] par(input logic [63:0] d); for (int i = 0; i < 8; i++) par[i] = ^d[8*i +: 8]; endfunction
  always_comb for (int m = 0; m < M; m++) h[m] = hash(ra[m]);
  for (genvar n = 0; n < N; n++) begin : g
    always_comb begin for (int m = 0; m < M; m++) c[n][m] = rv[m] && h[m] == n; w[n] = '0; for (int m = 1; m < M; m++) if (c[n][m] && (!c[n][w[n]] || age[m] > age[w[n]])) w[n] = m[$clog2(M)-1:0];
      ce[n] = |c[n]; we[n] = rw[w[n]]; ba[n] = ra[w[n]][B +: 8]; bd[n] = {par(rd[w[n]]), rd[w[n]]}; for (int i = 0; i < 8; i++) begin bm[n][8*i +: 8] = {8{rb[w[n]][i]}}; bm[n][64+i] = rb[w[n]][i]; end end
    sram #(.D(256)) u(.clk, .ce(ce[n]), .we(we[n]), .a(ba[n]), .d(bd[n]), .bm(bm[n]), .q(bq[n]));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) vq[n] <= 0; else begin vq[n] <= ce[n] & ~we[n]; wq[n] <= w[n]; end
  end
  always_comb begin rr = '0; for (int n = 0; n < N; n++) if (ce[n]) rr[w[n]] = 1; qv = '0; qd = '0; for (int n = 0; n < N; n++) if (vq[n]) begin qv[wq[n]] = 1; qd[wq[n]] |= bq[n][63:0] ^ {63'b0, par(bq[n][63:0]) != bq[n][71:64]}; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) age <= '0; else for (int m = 0; m < M; m++) if (rr[m] | ~rv[m]) age[m] <= '0; else if (~&age[m]) age[m] <= age[m] + 1;
endmodule
