module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic iv2,
  input logic [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3);
  logic [3:0] lz0; logic [7:0] nn0; wire [7:0] nx0 = in1[7:0]; always_comb begin lz0 = '0; for (int j=7;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = {nx0, nx0} >> (8 - lz0);
  logic [3:0] pv1; logic [7:0] pd1 [4]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) pv1 <= 0; else begin pv1 <= {pv1[2:0], iv1}; end always @(posedge ckb) begin pd1[0] <= in1; for (int j=1;j<4;j++) pd1[j] <= pd1[j-1]; end
  wire [7:0] nmq1 = pd1[3];
  typedef enum logic [2:0] {I2=3, L2=5, X2=0, D2=6} st2_t; st2_t cs2, ns2; logic [7:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (iv2) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[7:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [7:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= in2; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  assign ov0 = iv1; always_ff @(posedge ckb) od0 <= nn0;
  assign ov1 = pv1[3]; assign od1 = nmq1;
  assign ov2 = go2; assign od2 = fd2;
  assign ov3 = go2; always_ff @(posedge clk) od3 <= fd2;
endmodule
