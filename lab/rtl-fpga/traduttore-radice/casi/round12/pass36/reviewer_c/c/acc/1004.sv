module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic [31:0] in1,
  input logic iv2,
  input logic [127:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [15:0] od5);
  logic signed [7:0] a0 [3]; logic signed [7:0] b0 [3]; logic signed [11:0] ac0 [3]; logic signed [15:0] s0;
  for (genvar g=0;g<3;g++) begin : mac0 assign a0[g] = in0[(g*8) % 121 +: 8]; assign b0[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac0[g] <= 0; else begin if (iv0) ac0[g] <= cfg[15] ? '0 : ac0[g] - ((a0[g] * b0[g]) >>> cfg[2:0]); end end
  always_comb begin s0 = '0; for (int j=0;j<3;j++) s0 += ac0[j]; end
  logic signed [7:0] a1 [4]; logic signed [7:0] b1 [4]; logic signed [11:0] ac1 [4]; logic signed [15:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = s0[(g*8) % 9 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always @(posedge clk) begin if ((|s0[1:0])) ac1[g] <= cfg[15] ? '0 : ac1[g] + (a1[g] * b1[g]); if (!rst_n) ac1[g] <= '0; end end
  assign s1 = ac1[0] + ac1[1] + ac1[2] + ac1[3];
  logic [4:0] lz2; logic [15:0] nn2; wire [15:0] nx2 = s1[15:0]; always_comb begin lz2 = 16; for (int j=0;j<16;j++) if (nx2[j]) lz2 = 15-j; end assign nn2 = nx2 << lz2;
  typedef enum logic [1:0] {I3, L3, X3, D3} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; priority case (cs3) I3: if ((|s0[1:0])) ns3 = L3; L3: ns3 = en0 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge clk) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [15:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= s0; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic tg4; logic [2:0] sy4; logic [15:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (go3) tg4 <= ~tg4; end always @(posedge clk) if (go3) hd4 <= fd3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  logic [15:0] gq5; for (genvar g=0;g<2;g++) begin : cg5 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= (|s1[1:0]) & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq5[g*8 +: 8] <= g; else gq5[g*8 +: 8] <= nn2[g*8 +: 8] + 1; end
  logic [1:0] pv6; logic [1:0][15:0] pd6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv6 <= 0; end else if (en2) pv6 <= pv6 << 1 | (^sy4[2:1]); end always @(posedge clk) if (en2) pd6 <= {pd6[0:0], 16'(cq4)};
  wire [15:0] nmq6 = pd6[1];
  assign ov0 = (|s0[1:0]); always_ff @(posedge clk) od0 <= s0;
  assign ov1 = (|s1[1:0]); assign od1 = s1;
  assign ov2 = (|s1[1:0]); assign od2 = nn2;
  assign ov3 = go3; always_ff @(posedge clk) od3 <= fd3;
  assign ov4 = pv6[1]; always_ff @(posedge clk) od4 <= nmq6;
  assign ov5 = pv6[1]; assign od5 = nmq6;
endmodule
