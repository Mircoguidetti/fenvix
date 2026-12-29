module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in0[7:0]; always_comb begin lz0 = 8; for (int j=0;j<8;j++) if (nx0[j]) lz0 = 7-j; end assign nn0 = {nx0, nx0} >> (8 - lz0);
  logic [7:0] m1 [2];
  logic [0:0] wp1, rp1; logic [1:0] n1; wire full1 = n1 == 2; wire ne1 = n1 != 0; wire pu1 = iv0 & ~full1; wire po1 = en2 & ne1;
  always @(posedge clk) if (~rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 + 1; end
  always @(posedge clk) if (~rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 == 1 ? '0 : rp1 + 1'b1; end
  always @(posedge clk) if (~rst_n) n1 <= '0; else begin n1 <= n1 + pu1 - po1; end
  always @(posedge clk) if (pu1) m1[wp1] <= nn0;
  wire [7:0] nmq1 = m1[rp1];
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = in0[7:0]; function automatic logic [3:0] fz2(input logic [7:0] x); fz2 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz2 = fz2(nx2); assign nn2 = nx2 << lz2 >> cfg[1:0];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= nn0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= nn2;
  assign ov2 = iv0; assign od2 = nn2;
endmodule
