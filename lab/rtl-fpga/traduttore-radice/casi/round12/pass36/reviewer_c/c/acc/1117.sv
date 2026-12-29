module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  logic [23:0] gq0; for (genvar g=0;g<2;g++) begin : cg0 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv0 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq0[g*12 +: 12] <= in0[g*12 +: 12] + 1; end
  logic [23:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc) gq1[g*6 +: 6] <= gq0[g*6 +: 6] + 1; end
  wire signed [23:0] x2 = gq1; logic signed [15:0] y2; wire [4:0] sh2 = cfg[7:3];
  wire signed [23:0] z2 = (x2 >>> sh2) + $signed({1'b0, sh2 != 0 && x2[sh2 - 1]}); always_comb if (z2 > 32767) y2 = 32767; else if (z2 < -32768) y2 = {1'b1, {15{1'b0}}}; else y2 = z2[15:0];
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (iv0) ns3 = L3; L3: ns3 = en1 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [15:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= y2; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic tg4; logic [2:0] sy4; logic [15:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (go3) tg4 <= ~tg4; end always @(posedge clk) if (go3) hd4 <= fd3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  assign ov0 = iv0; assign od0 = gq0;
  assign ov1 = iv0; assign od1 = gq1;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= y2;
  assign ov3 = go3; assign od3 = fd3;
  assign ov4 = (^sy4[2:1]); always_ff @(posedge clk) od4 <= cq4;
endmodule
