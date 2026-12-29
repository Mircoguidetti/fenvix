module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic iv2,
  input logic [71:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2);
  wire signed [127:0] x0 = in0; logic signed [3:0] y0; wire [3:0] sh0 = cfg[7:3];
  wire signed [127:0] z0 = x0 >>> sh0; always_comb if (z0 > 7) y0 = 7; else if (z0 < -8) y0 = {1'b1, {3{1'b0}}}; else y0 = z0[3:0];
  logic tg1; logic [2:0] sy1; logic [15:0] hd1, cq1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv1) tg1 <= ~tg1; end always @(posedge ckb) if (iv1) hd1 <= in1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge ckb) if (^sy1[2:1]) cq1 <= hd1;
  typedef struct packed { logic [0:0] x; logic signed [13:0] y; logic [0:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge ckb) begin if ((^sy1[2:1])) p2 <= {p2[0], t2'(cq1)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y + p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  assign ov0 = iv0; always_ff @(posedge ckb) od0 <= y0;
  assign ov1 = (^sy1[2:1]); always_ff @(posedge ckb) od1 <= o2;
  assign ov2 = (^sy1[2:1]); assign od2 = o2;
endmodule
