// ==real1
module lane #(parameter int LANE = 0) (input clk, input [15:0] cfg, input [7:0] d, output reg [7:0] q);
  always_ff @(posedge clk) if (cfg[LANE*8 +: 8] == 8'h01) q <= d; else q <= q + d;
endmodule
module t(input clk, input [7:0] d, output [7:0] q0, q1, q2);
  lane #(0) a(clk, 16'h0100, d, q0); lane #(1) b(clk, 16'h0100, d, q1); lane #(2) c(clk, 16'h0100, d, q2);
endmodule
// ==real2
module lane #(parameter int LANE = 0) (input [15:0] cfg, input [7:0] d, output reg [7:0] q);
  always_comb case (cfg[LANE*8 +: 8]) 8'h00: q = 0; 8'h01: q = d; default: q = ~d; endcase
endmodule
module t(input [7:0] d, output [7:0] q0, q1, q2);
  lane #(0) a(16'h0201, d, q0); lane #(1) b(16'h0201, d, q1); lane #(2) c(16'h0201, d, q2);
endmodule
// ==real3
module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [9:0] init = 10'h2a5;
  always_ff @(posedge clk) if (init[15:8] != 0) q <= d; 
endmodule
// ==real4
module t(input [7:0] d, output [7:0] q);
  wire [9:0] init = 10'h2a5;
  assign q = init[15:8] ^ d;
endmodule
// ==loop1
module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] en = 6'h2a;
  always_comb begin q = 0; for (int i = 0; i < 8; i++) if (en[i]) q[i] = d[i]; end
endmodule
// ==loop2
module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] en = 6'h2a;
  genvar i; for (i = 0; i < 4; i++) begin : g always_comb if (en[2*i +: 2] == 2'd2) q[2*i +: 2] = d[2*i +: 2]; else q[2*i +: 2] = 0; end
endmodule
// ==wh
module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] n = 6'h02;
  always_comb begin q = d; repeat (n[8:4]) q = q + 1; end
endmodule
// ==wide_if
module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [69:0] init = 70'h3f_ffffffff_ffffffff;
  always_ff @(posedge clk) if (init[71:64] == 8'h3f) q <= d; else q <= ~d;
endmodule
