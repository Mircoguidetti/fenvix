module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic iv1,
  input logic [127:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [127:0] od1,
  output logic ov2,
  output logic [51:0] od2,
  output logic ov3,
  output logic [51:0] od3,
  output logic ov4,
  output logic [27:0] od4,
  output logic ov5,
  output logic [4:0] od5,
  output logic ov6,
  output logic [23:0] od6,
  output logic ov7,
  output logic [23:0] od7);
  logic tg0; logic [2:0] sy0; logic [127:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv1) tg0 <= ~tg0; end always @(posedge clk) if (iv1) hd0 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic [2:0] pv1; logic [2:0][127:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else pv1 <= pv1 << 1 | iv1; end always @(posedge clk) pd1 <= {pd1[1:0], 128'(in1)};
  wire [127:0] nmq1 = pd1[2];
  logic [4:0] a2 [4]; logic signed [4:0] b2 [4]; logic [47:0] ac2 [4]; logic signed [51:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in1[(g*5) % 124 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always @(posedge clk) begin if (iv1 & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] + ((a2[g] * b2[g]) >>> cfg[2:0]); if (!rst_n) ac2[g] <= 0; end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<4;j=j+1) s2 = s2 + $signed(ac2[j]); end
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if ((|s2[1:0])) ns3 = L3; L3: ns3 = en0 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge clk) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [51:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= s2; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [4:0] lz4; logic [27:0] nn4; wire [27:0] nx4 = s2[27:0]; function automatic logic [4:0] fz4(input logic [27:0] x); fz4 = 28; for (int j=27;j>=0;j--) if (x[j]) return 27 - j; endfunction assign lz4 = fz4(nx4); assign nn4 = nx4 << lz4;
  logic [4:0] mk5; wire [4:0] rq5x = nn4[4:0]; wire [4:0] hi5 = rq5x & mk5; wire [4:0] pk5 = |hi5 ? hi5 : rq5x; logic [4:0] gt5; always_comb begin gt5 = '0; for (int j=4;j>=0;j--) if (pk5[j]) gt5 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if ((|s2[1:0]) & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  logic [4:0] lz6; logic [23:0] nn6; wire [23:0] nx6 = fd3[23:0]; always_comb begin lz6 = '0; for (int j=23;j>=0;j--) begin if (nx6[j]) break; lz6 = lz6 + 1; end end assign nn6 = nx6 << lz6 >> cfg[1:0];
  logic [23:0] gq7; for (genvar g=0;g<4;g++) begin : cg7 logic l; wire gc; always @(*) if (~clk) l = go3 | te; assign gc = clk & l; always_ff @(posedge gc) gq7[g*6 +: 6] <= nn6[g*6 +: 6] + 1; end
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = pv1[2]; assign od1 = nmq1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = go3; always_ff @(posedge clk) od3 <= fd3;
  assign ov4 = (|s2[1:0]); assign od4 = nn4;
  assign ov5 = (|gt5); always_ff @(posedge clk) od5 <= gt5;
  assign ov6 = go3; assign od6 = nn6;
  assign ov7 = go3; always_ff @(posedge clk) od7 <= gq7;
endmodule
