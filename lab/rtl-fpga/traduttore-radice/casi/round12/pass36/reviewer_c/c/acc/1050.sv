module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic iv2,
  input logic signed [39:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [39:0] od2,
  output logic ov3,
  output logic [39:0] od3,
  output logic ov4,
  output logic [39:0] od4);
  logic tg0; logic [2:0] sy0; logic [39:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv2) tg0 <= ~tg0; end always @(posedge clk) if (iv2) hd0 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic [3:0] pv1; logic [3:0][7:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else if (en1) pv1 <= pv1 << 1 | iv1; end always @(posedge clk) if (en1) pd1 <= {pd1[2:0], 8'(in1)};
  wire [7:0] nmq1 = pd1[3];
  logic tg2; logic [2:0] sy2; logic [39:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if ((^sy0[2:1])) tg2 <= ~tg2; end always @(posedge clk) if ((^sy0[2:1])) hd2 <= cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic tg3; logic [2:0] sy3; logic [39:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if ((^sy0[2:1])) tg3 <= ~tg3; end always @(posedge clk) if ((^sy0[2:1])) hd3 <= cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  logic [39:0] m4 [4];
  logic [1:0] wp4, rp4; logic [2:0] n4; wire full4 = n4 == 4; wire ne4 = n4 != 0; wire pu4 = (^sy2[2:1]) & ~full4; wire po4 = en1 & ne4;
  always @(posedge clk) if (~rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 == 3 ? '0 : wp4 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 + 1; end
  always @(posedge clk) if (~rst_n) n4 <= '0; else begin n4 <= n4 + pu4 - po4; end
  always @(posedge clk) if (pu4) m4[wp4] <= cq2;
  wire [39:0] nmq4 = m4[rp4];
  typedef struct packed { logic [9:0] x; logic signed [24:0] y; logic [4:0] z; } t5; t5 [1:0] p5; t5 o5; always_ff @(posedge clk) begin if ((^sy3[2:1])) p5 <= {p5[0], t5'(cq3)}; o5.x <= p5[1].x + p5[0].y; o5.y <= p5[cfg[0]].y * p5[0].x; o5.z <= p5[0].x > p5[1].z ? p5[1].z : -p5[0].y; end
  assign ov0 = (^sy0[2:1]); always_ff @(posedge clk) od0 <= cq0;
  assign ov1 = pv1[3]; assign od1 = nmq1;
  assign ov2 = (^sy3[2:1]); assign od2 = cq3;
  assign ov3 = ne4; assign od3 = nmq4;
  assign ov4 = (^sy3[2:1]); always_ff @(posedge clk) od4 <= o5;
endmodule
