module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [15:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [6:0] od0,
  output logic ov1,
  output logic [6:0] od1);
  wire signed [15:0] x0 = in0; logic signed [6:0] y0; wire [2:0] sh0 = cfg[7:3];
  wire signed [15:0] z0 = x0 >>> sh0; always_comb if (z0 > 63) y0 = 63; else if (z0 < -64) y0 = {1'b1, {6{1'b0}}}; else y0 = z0[6:0];
  logic [1:0] pv1; logic [1:0][6:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else if (en2) pv1 <= pv1 << 1 | iv0; end always @(posedge clk) if (en2) pd1 <= {pd1[0:0], 7'(y0)};
  wire [6:0] nmq1 = pd1[1];
  typedef enum logic [3:0] {I3=1, L3=2, X3=4, D3=8} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (pv1[1]) ns3 = L3; L3: ns3 = en1 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs3 <= I3; end else cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [6:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= nmq1; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= y0;
  assign ov1 = go3; assign od1 = fd3;
endmodule
