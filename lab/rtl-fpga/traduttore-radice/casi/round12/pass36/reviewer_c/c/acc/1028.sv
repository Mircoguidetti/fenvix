module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic iv1,
  input logic [31:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2);
  wire signed [23:0] x0 = in0; logic signed [3:0] y0; wire [2:0] sh0 = cfg[7:3];
  wire signed [23:0] z0 = (x0 >>> sh0) + $signed({1'b0, sh0 != 0 && x0[sh0 - 1]}); always_comb if (z0 > 7) y0 = 7; else if (z0 < -8) y0 = {1'b1, {3{1'b0}}}; else y0 = z0[3:0];
  logic tg1; logic [2:0] sy1; logic [23:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge clk) if (iv0) hd1 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= y0;
  assign ov1 = iv0; assign od1 = y0;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= y0;
endmodule
