module t(
  input logic clk,
  input logic ckb,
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
  output logic [23:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [4:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en2 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[4:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always @(posedge clk) if (~rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [23:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic signed [7:0] a1 [3]; logic signed [7:0] b1 [3]; logic signed [47:0] ac1 [3]; logic signed [51:0] s1;
  for (genvar g=0;g<3;g++) begin : mac1 assign a1[g] = in0[(g*8) % 17 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac1[g] <= 0; else begin if (iv0 & en1) ac1[g] <= cfg[15] ? '0 : ac1[g] + (48'(a1[g]) * b1[g]); end end
  always_comb begin s1 = '0; for (int j=0;j<3;j++) s1 += ac1[j]; end
  logic [2:0] pv2; logic [23:0] pd2 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin if (en1) pv2 <= {pv2[1:0], go0}; end always @(posedge clk) if (en1) begin pd2[0] <= fd0; for (int j=1;j<3;j++) pd2[j] <= pd2[j-1]; end
  wire [23:0] nmq2 = pd2[2];
  typedef struct packed { logic signed [2:0] x; logic [18:0] y; logic signed [1:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (pv2[2]) p3 <= {p3[0], t3'(nmq2)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y + p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  wire signed [51:0] x4 = s1; logic signed [3:0] y4; wire [4:0] sh4 = cfg[7:3];
  function automatic logic signed [3:0] fs4(input logic signed [51:0] q); if (q > 52'sd7) return 7; if (q < -52'sd8) return -8; return q; endfunction wire signed [51:0] z4 = (x4 >>> sh4) + $signed({1'b0, sh4 != 0 && x4[sh4 - 1]}); always_comb y4 = fs4(z4);
  wire signed [23:0] x5 = o3; logic signed [15:0] y5; wire [2:0] sh5 = cfg[7:3];
  function automatic logic signed [15:0] fs5(input logic signed [23:0] q); if (q > 24'sd32767) return 32767; if (q < -24'sd32768) return -32768; return q; endfunction wire signed [23:0] z5 = x5 >>> sh5; always_comb y5 = fs5(z5);
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = pv2[2]; always_ff @(posedge clk) od1 <= nmq2;
  assign ov2 = pv2[2]; always_ff @(posedge clk) od2 <= o3;
  assign ov3 = iv0; assign od3 = y4;
  assign ov4 = pv2[2]; always_ff @(posedge clk) od4 <= y5;
endmodule
