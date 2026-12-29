module t(input logic clk, rst, rq, wr, fill, input logic [15:0] ad, input logic [31:0] wd, fd, output logic hit, output logic [31:0] rd, output logic [1:0] way, output logic wb);
 typedef struct packed { logic v, d; logic [9:0] tag; } tg_t; tg_t tags [0:1][0:15]; logic [31:0] data [0:31]; logic lru [16]; wire [3:0] ix = ad[5:2]; wire [9:0] tg = ad[15:6]; logic [1:0] h;
 for (genvar w=0;w<2;w++) assign h[w] = tags[w][ix].v && tags[w][ix].tag == tg; assign hit = rq && |h; assign way = h; assign rd = data[{h[1],ix}]; assign wb = fill & tags[lru[ix]][ix].v & tags[lru[ix]][ix].d;
 always_ff @(posedge clk) if (rst) begin foreach (tags[i,j]) tags[i][j].v <= 0; foreach (lru[i]) lru[i] <= 0; end else begin if (hit) begin lru[ix] <= ~h[1]; if (wr) begin data[{h[1],ix}] <= wd; tags[h[1]][ix].d <= 1; end end else if (fill) begin tags[lru[ix]][ix] <= '{v:1, d:0, tag:tg}; data[{lru[ix],ix}] <= fd; end end
endmodule
