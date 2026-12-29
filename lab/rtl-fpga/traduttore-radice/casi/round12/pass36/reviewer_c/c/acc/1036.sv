module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
  input logic iv2,
  input logic signed [8:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [8:0] od3);
  logic [8:0] m1 [8];
  logic [2:0] wp1, rp1; logic [3:0] n1; wire full1 = n1 == 8; wire ne1 = n1 != 0; wire pu1 = iv2 & ~full1; wire po1 = en0 & ne1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 7 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= n1 + pu1 - po1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in2;
  wire [8:0] nmq1 = m1[rp1];
  logic tg2; logic [2:0] sy2; logic [8:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv2) tg2 <= ~tg2; end always @(posedge clk) if (iv2) hd2 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic tg4; logic [2:0] sy4; logic [8:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if ((^sy2[2:1])) tg4 <= ~tg4; end always @(posedge clk) if ((^sy2[2:1])) hd4 <= cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  assign ov0 = iv2; assign od0 = in2;
  assign ov1 = (^sy2[2:1]); always_ff @(posedge clk) od1 <= cq2;
  assign ov2 = iv2; assign od2 = in2;
  assign ov3 = (^sy4[2:1]); assign od3 = cq4;
endmodule
