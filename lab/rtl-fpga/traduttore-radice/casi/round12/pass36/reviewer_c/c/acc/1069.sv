module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [8:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
  input logic iv2,
  input logic signed [63:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [27:0] od3,
  output logic ov4,
  output logic [27:0] od4);
  typedef enum logic [1:0] {I0, L0, X0, D0} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv2) ns0 = L0; L0: ns0 = en1 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [63:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in2; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [4:0] lz1; logic [27:0] nn1; wire [27:0] nx1 = fd0[27:0]; always_comb begin lz1 = 28; for (int j=0;j<28;j++) if (nx1[j]) lz1 = 27-j; end assign nn1 = {nx1, nx1} >> (28 - lz1);
  logic [3:0] a2 [2]; logic signed [3:0] b2 [2]; logic [11:0] ac2 [2]; logic signed [15:0] s2;
  for (genvar g=0;g<2;g++) begin : mac2 assign a2[g] = fd0[(g*4) % 61 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) begin ac2[g] <= cfg[15] ? '0 : ac2[g] - (a2[g] * b2[g]); if (!rst_n) ac2[g] <= '0; end end
  assign s2 = ac2[0] + ac2[1];
  typedef struct packed { logic signed [0:0] x; logic signed [0:0] y; logic signed [25:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (go0) p3 <= {p3[0], t3'(nn1)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y ^ p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = go0; assign od1 = nn1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = go0; always_ff @(posedge clk) od3 <= o3;
  assign ov4 = go0; always_ff @(posedge clk) od4 <= o3;
endmodule
