module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [15:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  logic tg0; logic [2:0] sy0; logic [15:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge clk) if (iv0) hd0 <= in0; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge ckb) if (^sy0[2:1]) cq0 <= hd0;
  typedef struct packed { logic [0:0] x; logic signed [0:0] y; logic signed [13:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv0) p1 <= {p1[0], t1'(in0)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y >>> p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [2:0] pv2; logic [15:0] pd2 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin pv2 <= {pv2[1:0], iv0}; end always @(posedge clk) begin pd2[0] <= in0; for (int j=1;j<3;j++) pd2[j] <= pd2[j-1]; end
  wire [15:0] nmq2 = pd2[2];
  logic [4:0] lz3; logic [15:0] nn3; wire [15:0] nx3 = o1[15:0]; always_comb begin lz3 = 16; for (int j=0;j<16;j++) if (nx3[j]) lz3 = 15-j; end assign nn3 = {nx3, nx3} >> (16 - lz3);
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = iv0; assign od1 = o1;
  assign ov2 = iv0; assign od2 = nn3;
  assign ov3 = iv0; assign od3 = nn3;
endmodule
