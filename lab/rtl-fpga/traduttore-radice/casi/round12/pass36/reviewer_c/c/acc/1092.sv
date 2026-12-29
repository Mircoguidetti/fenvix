module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic signed [8:0] in1,
  input logic iv2,
  input logic signed [127:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [6:0] od1,
  output logic ov2,
  output logic [6:0] od2);
  logic [3:0] lz0; logic [8:0] nn0; wire [8:0] nx0 = in1[8:0]; function automatic logic [3:0] fz0(input logic [8:0] x); fz0 = 9; for (int j=8;j>=0;j--) if (x[j]) return 8 - j; endfunction assign lz0 = fz0(nx0); assign nn0 = nx0 << lz0;
  logic tg1; logic [2:0] sy1; logic [127:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv2) tg1 <= ~tg1; end always @(posedge clk) if (iv2) hd1 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  wire signed [8:0] x2 = nn0; logic signed [6:0] y2; wire [4:0] sh2 = cfg[7:3];
  wire signed [8:0] z2 = (x2 + (sh2 == 0 ? 0 : (9'sd1 <<< (sh2 - 1)))) >>> sh2; assign y2 = (&z2[8:6] | ~|z2[8:6]) ? z2[6:0] : {z2[8], {6{~z2[8]}}};
  assign ov0 = iv1; always_ff @(posedge ckb) od0 <= nn0;
  assign ov1 = iv1; assign od1 = y2;
  assign ov2 = iv1; assign od2 = y2;
endmodule
