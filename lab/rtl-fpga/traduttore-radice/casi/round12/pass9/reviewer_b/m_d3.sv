module plru #(parameter WAYS = 8)(input clk, input rst_n, input acc, input [$clog2(WAYS)-1:0] way, output logic [$clog2(WAYS)-1:0] vic); localparam L = $clog2(WAYS); logic [WAYS-1:1] tr, nt;
  always_comb begin int n; nt = tr; n = 1; for (int l = L-1; l >= 0; l--) begin nt[n] = ~way[l]; n = 2*n + int'(way[l]); end end
  always_comb begin int n; n = 1; vic = '0; for (int l = L-1; l >= 0; l--) begin vic[l] = tr[n]; n = 2*n + int'(tr[n]); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) tr <= '0; else if (acc) tr <= nt; endmodule
module t(input clk, input rst_n, input acc, input [2:0] w, input [3:0] ix, input [19:0] tag, input fill, output hit, output [2:0] vic, output logic [19:0] ev);
  typedef struct packed { logic v, d; logic [17:0] t; } l_t; l_t m[16][8]; logic [7:0] h; for (genvar i = 0; i < 8; i++) assign h[i] = m[ix][i].v && m[ix][i].t == tag[17:0]; assign hit = |h; plru p(.clk, .rst_n, .acc, .way(w), .vic);
  always_ff @(posedge clk) begin ev <= m[ix][vic]; if (fill) m[ix][vic] <= '{v: 1, d: tag[19], t: tag[17:0]}; else if (hit & tag[18]) m[ix][w].d <= 1; end
endmodule
