// delta rules on weights: stream decoder of variable length codes (Huffman-like) with 64 bit window, 4 symbols each clock, function returning struct, loops with continue, table made by a constant function
package vl; typedef struct packed { logic [3:0] len; logic [7:0] sym; logic ok; } hit_t; typedef struct packed { logic [2:0] n; logic [3:0][7:0] s; logic [6:0] used; } out_t; typedef hit_t [63:0] tab_t;
  function automatic tab_t mk(); tab_t t; for (int i = 0; i < 64; i++) begin t[i] = '0; if (!i[5]) t[i] = '{4'd1, 8'd0, 1'b1}; else if (!i[4]) t[i] = '{4'd3, 8'(i[3]) + 8'd1, 1'b1}; else if (!i[3]) t[i] = '{4'd5, 8'd3 + 8'(i[2:1]), 1'b1}; else if (!i[2]) t[i] = '{4'd6, 8'hf0 | 8'(i[1:0]), 1'b1}; end return t; endfunction localparam tab_t TAB = mk();
  function automatic out_t dec(input logic [63:0] w, input logic [6:0] av); out_t o; o = '0; for (int k = 0; k < 4; k++) begin logic [5:0] p; hit_t h; if (o.used >= av) break; p = 6'(w >> (7'd58 - o.used)); h = TAB[p]; if (!h.ok) begin if (av - o.used < 14) break; o.s[o.n] = 8'(w >> (7'd50 - o.used)); o.used += 14; o.n++; continue; end if (o.used + h.len > av) break; if (h.sym == 8'd0 && k == 3) continue; o.s[o.n] = h.sym; o.n++; o.used += 7'(h.len); end return o; endfunction
endpackage
module e04 import vl::*; (input logic clk, rst_n, input logic v, input logic [31:0] d, output logic r, output logic [2:0] n, output logic [3:0][7:0] s, input logic rd);
  logic [63:0] b; logic [6:0] c; out_t o; assign o = dec(b, c), r = c <= 32; assign n = o.n, s = o.s; logic [6:0] c1; logic [63:0] b1;
  always_comb begin c1 = c; b1 = b; if (rd) begin c1 -= o.used; b1 <<= o.used; end if (v && r) begin b1 |= {32'b0, d} << (7'd32 - c1); c1 += 32; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= '0; c <= '0; end else begin b <= b1; c <= c1; end
endmodule
