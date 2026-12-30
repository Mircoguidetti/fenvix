// half register and half wire: packed, struct, array of structs, with reset, enable, two processes, latch part, through a port
module x01_s(input logic ck, input logic [2:0] i, output logic [2:0] o); always_ff @(posedge ck) o <= i; endmodule
module x01(input logic clk, rn, en, input logic [7:0] d, output logic [8:0] p, output logic [15:0] q, output logic [3:0][3:0] t, output logic [11:0] w, output logic [5:0] z);
  assign p[0] = d[0]; always_ff @(posedge clk) p[8:1] <= p[7:0] ^ d;
  struct packed {logic [7:0] c; logic [7:0] r;} s; assign s.c = s.r + d; always_ff @(posedge clk or negedge rn) if (!rn) s.r <= 1; else if (en) s.r <= s.c; assign q = s;
  typedef struct packed {logic v; logic [2:0] x;} e_t; e_t [3:0] a; for (genvar i = 0; i < 4; i++) begin assign a[i].v = |a[i].x & en; always_ff @(posedge clk) if (a[(i + 1) % 4].v) a[i].x <= a[(i + 1) % 4].x + 1; else a[i].x <= d[2:0] ^ 3'(i); end assign t = a;
  logic [11:0] h; x01_s u(.ck(clk), .i(h[4:2]), .o(h[7:5])); assign h[4:2] = d[3:1], h[1:0] = h[6:5]; always_ff @(negedge clk) h[11:8] <= h[7:4]; assign w = h;
  assign z = {h[2:0], h[9:7]};
endmodule
