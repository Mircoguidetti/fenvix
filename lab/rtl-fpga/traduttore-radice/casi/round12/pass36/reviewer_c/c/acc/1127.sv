module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic iv1,
  input logic [127:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2);
  logic [127:0] m0 [5];
  logic [2:0] wp0, rp0; logic [3:0] n0; wire full0 = n0 == 5; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en1 & ne0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 4 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 4 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= n0 + pu0 - po0; end
  always @(posedge clk) if (pu0) m0[wp0] <= in1;
  wire [127:0] nmq0 = m0[rp0];
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = in1[7:0]; always_comb begin lz1 = '0; for (int j=7;j>=0;j--) begin if (nx1[j]) break; lz1 = lz1 + 1; end end assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = nn1[7:0]; always_comb begin lz2 = '0; for (int j=7;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = {nx2, nx2} >> (8 - lz2);
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= nn2;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= nn2;
endmodule
