module cache #(parameter SETS=8, WAYS=4, LW=32) (input logic clk, rst, req, we, input logic [15:0] addr, input logic [31:0] wd, output logic hit, output logic [31:0] rd, output logic [15:0] evict, output logic [WAYS-1:0] hv);
  localparam IW=$clog2(SETS), TW=16-IW-2; typedef struct packed {logic v, d; logic [TW-1:0] tag;} tag_t;
  tag_t tags [SETS][WAYS]; logic [LW-1:0] data [SETS][WAYS]; logic [WAYS-2:0] plru [SETS]; logic [IW-1:0] ix; logic [TW-1:0] tg; assign {tg, ix} = addr[15:2]; logic [$clog2(WAYS)-1:0] way, vic;
  always_comb begin hit = 0; way = '0; hv = '0; for (int w = 0; w < WAYS; w++) if (tags[ix][w].v && tags[ix][w].tag == tg) begin hit = req; way = w[$clog2(WAYS)-1:0]; hv[w] = 1; end end
  always_comb begin vic[1] = plru[ix][0]; vic[0] = plru[ix][0] ? plru[ix][2] : plru[ix][1]; end
  assign rd = data[ix][way];
  always_ff @(posedge clk) if (rst) begin for (int s = 0; s < SETS; s++) begin plru[s] <= '0; for (int w = 0; w < WAYS; w++) begin tags[s][w].v <= 0; tags[s][w].d <= 0; end end evict <= '0; end
   else if (req) begin automatic logic [1:0] u = hit ? way : vic; plru[ix][0] <= ~u[1]; if (u[1]) plru[ix][2] <= ~u[0]; else plru[ix][1] <= ~u[0]; if (we) begin data[ix][u] <= wd; tags[ix][u] <= '{v: 1, d: 1, tag: tg}; end else if (!hit) begin data[ix][u] <= {addr, ~addr}; tags[ix][u] <= '{1'b1, 1'b0, tg}; end if (!hit && tags[ix][u].v && tags[ix][u].d) evict <= {tags[ix][u].tag, ix, 2'b00}; end
endmodule
