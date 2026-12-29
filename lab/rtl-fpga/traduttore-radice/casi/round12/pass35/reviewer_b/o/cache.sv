module cache(input logic clk, rst, req, wr, input logic [31:0] addr, input logic [31:0] wd, input logic fill, input logic [31:0] fd, output logic hit, dirty, output logic [31:0] rd, output logic [1:0] way);
  typedef struct packed {logic v, d; logic [21:0] tag;} line_t;
  line_t t0 [0:63], t1 [0:63]; logic [31:0] d0 [0:63]; logic [31:0] d1 [0:63]; logic [63:0] lru;
  wire [5:0] ix = addr[7:2]; wire [21:0] tg = addr[31:10] ^ {20'b0, addr[9:8]};
  wire h0 = t0[ix].v && t0[ix].tag == tg, h1 = t1[ix].v && t1[ix].tag == tg;
  assign hit = req & (h0 | h1); assign way = {h1, h0}; assign rd = h0 ? d0[ix] : h1 ? d1[ix] : '0; assign dirty = lru[ix] ? t1[ix].d : t0[ix].d;
  always_ff @(posedge clk) if (rst) lru <= '0; else if (req) begin
    if (hit) begin
      lru[ix] <= h0;
      if (wr) begin if (h0) begin d0[ix] <= wd; t0[ix] <= '{v: 1, d: 1, tag: tg}; end else begin d1[ix] <= wd; t1[ix] <= '{1'b1, 1'b1, tg}; end end
    end else if (fill) begin
      if (lru[ix]) begin t1[ix] <= '{1'b1, 1'b0, tg}; d1[ix] <= fd; end else begin t0[ix] <= '{1'b1, 1'b0, tg}; d0[ix] <= fd; end
    end
  end
endmodule
