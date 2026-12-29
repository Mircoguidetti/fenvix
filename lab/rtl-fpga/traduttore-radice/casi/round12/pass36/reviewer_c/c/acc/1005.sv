module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic signed [31:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [31:0] od2);
  logic tg0; logic [2:0] sy0; logic [31:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv1) tg0 <= ~tg0; end always @(posedge clk) if (iv1) hd0 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic [3:0] pv1; logic [31:0] pd1 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv1 <= 0; else begin if (en0) pv1 <= {pv1[2:0], (^sy0[2:1])}; end always @(posedge clk) if (en0) begin pd1[0] <= cq0; for (int j=1;j<4;j++) pd1[j] <= pd1[j-1]; end
  wire [31:0] nmq1 = pd1[3];
  logic [31:0] gq2; for (genvar g=0;g<1;g++) begin : cg2 logic l; wire gc; always_latch if (!clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*32 +: 32] <= g; else gq2[g*32 +: 32] <= in1[g*32 +: 32] ; end
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = pv1[3]; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= gq2;
endmodule
