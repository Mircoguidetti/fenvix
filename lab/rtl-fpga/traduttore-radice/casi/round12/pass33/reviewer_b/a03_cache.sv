module t #(parameter SETS = 8, WAYS = 2, TW = 9)(input clk, rst, input req, we, input [TW+4:0] adr, input [31:0] wd, input [3:0] be, output logic hit, output logic [31:0] rd, output logic wb, output logic [TW+4:0] wba,
  input fill, input [31:0] fd);
  localparam S = $clog2(SETS);
  typedef struct packed { logic v, d; logic [TW-1:0] tag; } line_t;
  line_t tags [SETS][WAYS]; logic [31:0] data [SETS][WAYS]; logic lru [SETS];
  wire [S-1:0] set = adr[2 +: S]; wire [TW-1:0] tag = adr[TW+4 -: TW];
  logic [WAYS-1:0] h; logic way;
  always_comb begin
    for (int w = 0; w < WAYS; w++) h[w] = tags[set][w].v && tags[set][w].tag == tag;
    hit = req & |h; way = hit ? h[1] : lru[set]; rd = data[set][h[1]];
    wb = req & !hit & tags[set][lru[set]].v & tags[set][lru[set]].d; wba = {tags[set][lru[set]].tag, set, 2'b0};
  end
  always_ff @(posedge clk) begin
    if (rst) begin for (int i = 0; i < SETS; i++) begin lru[i] <= 0; for (int w = 0; w < WAYS; w++) tags[i][w] <= '0; end end
    else if (req) begin
      if (hit) begin lru[set] <= ~way; if (we) begin tags[set][way].d <= 1; for (int b = 0; b < 4; b++) if (be[b]) data[set][way][8*b +: 8] <= wd[8*b +: 8]; end end
      else if (fill) begin tags[set][way] <= '{v: 1, d: we, tag: tag}; data[set][way] <= we ? wd : fd; lru[set] <= ~lru[set]; end
    end
  end
endmodule
