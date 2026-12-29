module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2);
  logic [2:0] pv0; logic [63:0] pd0 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin pv0 <= {pv0[1:0], iv1}; end always @(posedge clk) begin pd0[0] <= in1; for (int j=1;j<3;j++) pd0[j] <= pd0[j-1]; end
  wire [63:0] nmq0 = pd0[2];
  logic tg1; logic [2:0] sy1; logic [127:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge clk) if (iv0) hd1 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = nmq0[7:0]; always_comb begin lz2 = '0; for (int j=7;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = {nx2, nx2} >> (8 - lz2);
  assign ov0 = pv0[2]; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = pv0[2]; always_ff @(posedge clk) od1 <= nn2;
  assign ov2 = pv0[2]; always_ff @(posedge clk) od2 <= nn2;
endmodule
