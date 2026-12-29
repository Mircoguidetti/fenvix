module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic [127:0] in1,
  input logic iv2,
  input logic [63:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [63:0] od1);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [4:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv2) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[4:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs0 <= I0; end else cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [63:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in2; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [1:0] pv1; logic [127:0] pd1 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv1 <= 0; else begin if (en2) pv1 <= {pv1[0:0], iv1}; end always @(posedge clk) if (en2) begin pd1[0] <= in1; for (int j=1;j<2;j++) pd1[j] <= pd1[j-1]; end
  wire [127:0] nmq1 = pd1[1];
  logic [63:0] m2 [8];
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 8; wire ne2 = n2 != 0; wire pu2 = iv2 & ~full2; wire po2 = en1 & ne2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 7 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= in2;
  wire [63:0] nmq2 = m2[rp2];
  logic [6:0] lz3; logic [63:0] nn3; wire [63:0] nx3 = nmq1[63:0]; always_comb begin lz3 = '0; for (int j=63;j>=0;j--) begin if (nx3[j]) break; lz3 = lz3 + 1; end end assign nn3 = nx3 << lz3;
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = pv1[1]; assign od1 = nn3;
endmodule
