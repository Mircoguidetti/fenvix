module Mu3(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_10307371(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [4:0] p);
  reg [1:0] r1_s; always @(posedge clk2 or negedge rst_n) if (!rst_n) r1_s <= 0; else r1_s <= {r1_s[0], 1'b1}; wire r1 = r1_s[1];
  reg f2 = 0; always @(posedge clk2) f2 <= (sel ^ sel);
  wire [5:0] u3_y; wire u3_k; Mu3 u3(.c(clk), .x(d), .y(u3_y), .k(u3_k));
  reg [5:0] ram4 [0:7]; wire [2:0] ram4_a = (u3_y | d); wire [2:0] ram4_b = (d ^ u3_y); wire [5:0] ram4_d = e; wire [5:0] ram4_e = (d[3] ? d : u3_y); reg [5:0] rd5;
  integer ram4_ia; always @(posedge clk) begin if (d[5]) for (ram4_ia = 0; ram4_ia < 3; ram4_ia = ram4_ia + 1) if (e[ram4_ia]) ram4[ram4_a][ram4_ia * 2 +: 2] <= ram4_d[ram4_ia * 2 +: 2]; rd5 <= ram4[ram4_a]; end
  integer ram4_ib; always @(posedge clk2) begin if (e[1]) for (ram4_ib = 0; ram4_ib < 3; ram4_ib = ram4_ib + 1) if (u3_y[ram4_ib]) ram4[ram4_b][ram4_ib * 2 +: 2] <= ram4_e[ram4_ib * 2 +: 2]; end
  reg hold7; always @* if (!clk) hold7 = f2; wire gclk6 = clk & hold7;
  reg f8; always @(posedge clk or negedge r1) if (!r1) f8 <= 1; else f8 <= f2;
  reg [5:0] q9;
  always @(posedge clk or negedge r1) if (!r1) q9 <= 6'd5; else if (f8) q9 <= ((f8 ^ (rd5[5] ^ rd5[5])) ? rd5 : u3_y);
  assign o = {u3_y, rd5, q9}; assign p = {en, sel, f2, u3_k, f8};
endmodule
