module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [3:0] in0,
  input logic iv1,
  input logic [127:0] in1,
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
  logic [3:0] m0 [4];
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 4; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en0 & ne0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 3 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 3 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in0;
  wire [3:0] nmq0 = m0[rp0];
  logic tg2; logic [2:0] sy2; logic [3:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv0) tg2 <= ~tg2; end always @(posedge clk) if (iv0) hd2 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  assign ov0 = ne0; assign od0 = nmq0;
  assign ov1 = (^sy2[2:1]); assign od1 = cq2;
  assign ov2 = (^sy2[2:1]); always_ff @(posedge clk) od2 <= cq2;
endmodule
