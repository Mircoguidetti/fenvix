module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [7:0] od3);
  (* ram_style = "block" *) logic [31:0] sm0 [0:7]; logic [2:0] wa0, ra0; logic [31:0] rq0, r20;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa0 <= 0; else begin if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[5:3];
  always @(posedge clk) begin if (iv0) sm0[wa0] = in0; rq0 <= sm0[ra0]; end
  always @(posedge clk) r20 <= rq0;
  logic tg1; logic [2:0] sy1; logic [31:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge clk) if (iv0) hd1 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic [31:0] gq2; for (genvar g=0;g<2;g++) begin : cg2 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*16 +: 16] <= g; else gq2[g*16 +: 16] <= in0[g*16 +: 16] ; end
  logic signed [3:0] a3 [3]; logic signed [3:0] b3 [3]; logic signed [23:0] ac3 [3]; logic signed [27:0] s3;
  for (genvar g=0;g<3;g++) begin : mac3 assign a3[g] = gq2[(g*4) % 29 +: 4]; assign b3[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac3[g] <= '1; else begin if (iv0 & en2) ac3[g] <= cfg[15] ? '0 : ac3[g] + (cfg[4] ? a3[g] * b3[g] : a3[g] - b3[g]); end end
  assign s3 = ac3[0] + ac3[1] + ac3[2];
  typedef struct packed { logic [10:0] x; logic signed [5:0] y; logic signed [14:0] z; } t4; t4 [1:0] p4; t4 o4; always_ff @(posedge clk) begin if (iv0) p4 <= {p4[0], t4'(gq2)}; o4.x <= p4[1].x + p4[0].y; o4.y <= p4[cfg[0]].y + p4[0].x; o4.z <= p4[0].x > p4[1].z ? p4[1].z : -p4[0].y; end
  logic [7:0] mk5; wire [7:0] rq5x = s3[7:0]; wire [7:0] hi5 = rq5x & mk5; wire [7:0] pk5 = |hi5 ? hi5 : rq5x; logic [7:0] gt5; assign gt5 = pk5 & -pk5; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if (iv0 & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  assign ov0 = ^rq0; assign od0 = rq0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= gq2;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= s3;
  assign ov3 = (|gt5); always_ff @(posedge clk) od3 <= gt5;
endmodule
