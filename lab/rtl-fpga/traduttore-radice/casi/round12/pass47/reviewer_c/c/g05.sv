// decompressor: variable length zero run decode, 16 output lanes, while style parse by for, barrel shift buffer 256 bits, function returning struct
package zr; typedef struct packed {logic [15:0][7:0] d; logic [4:0] n; logic [7:0] used; logic bad;} r_t;
 function automatic r_t dec(input logic [255:0] b, input logic [8:0] have); r_t r; int p, o; r = '0; p = 0; o = 0;
  for (int i = 0; i < 16; i++) begin if (o >= 16) break; if (p + 9 > int'(have)) break; if (b[p]) begin r.d[o] = b[p+1 +: 8]; p += 9; o++; end else begin automatic int z = int'(b[p+1 +: 3]) + 1; if (o + z > 16) begin r.bad = 1; break; end p += 4; o += z; end end r.n = 5'(o); r.used = 8'(p); return r; endfunction endpackage
module g05 import zr::*; (input logic clk, rst_n, iv, output logic ir, input logic [127:0] d, output logic ov, input logic orr, output logic [15:0][7:0] q, output logic [4:0] n, output logic bad);
  logic [255:0] b; logic [8:0] h; r_t r; assign r = dec(b, h); assign ir = h <= 128; assign ov = r.n != 0; assign q = r.d; assign n = r.n; assign bad = r.bad;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= '0; h <= '0; end else begin automatic logic [255:0] t = b; automatic logic [8:0] k = h; if (ov && orr) begin t >>= r.used; k -= 9'(r.used); end if (iv && ir) begin t |= 256'(d) << k; k += 128; end b <= t; h <= k; end
endmodule
