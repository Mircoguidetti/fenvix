module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [2:0] od0,
  output logic ov1,
  output logic [2:0] od1);
  logic [2:0] mk0; wire [2:0] rq0x = in0[2:0]; wire [2:0] hi0 = rq0x & mk0; wire [2:0] pk0 = |hi0 ? hi0 : rq0x; logic [2:0] gt0; always_comb begin gt0 = '0; for (int j=2;j>=0;j--) if (pk0[j]) gt0 = 3'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk0 <= '1; end else if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  (* ram_style = "block" *) logic [2:0] sm1 [15:0]; logic [3:0] wa1, ra1; logic [2:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if ((|gt0)) wa1 <= wa1 + 1; end
  assign ra1 = cfg[6:3];
  always @(posedge clk) if ((|gt0)) sm1[wa1] <= gt0; always @(posedge clk) if (en0) rq1 <= sm1[ra1];
  always @(posedge clk) r21 <= rq1;
  logic [3:0] pv2; logic [2:0] pd2 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin if (en0) pv2 <= {pv2[2:0], (|gt0)}; end always @(posedge clk) if (en0) begin pd2[0] <= r21; for (int j=1;j<4;j++) pd2[j] <= pd2[j-1]; end
  wire [2:0] nmq2 = pd2[3];
  assign ov0 = (|gt0); always_ff @(posedge clk) od0 <= gt0;
  assign ov1 = pv2[3]; always_ff @(posedge clk) od1 <= nmq2;
endmodule
