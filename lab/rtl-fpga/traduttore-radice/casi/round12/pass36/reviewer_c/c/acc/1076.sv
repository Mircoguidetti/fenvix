module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [19:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [3:0] od4,
  output logic ov5,
  output logic [3:0] od5,
  output logic ov6,
  output logic [3:0] od6);
  logic [3:0] mk0; wire [3:0] rq0x = in0[3:0]; wire [3:0] hi0 = rq0x & mk0; wire [3:0] pk0 = |hi0 ? hi0 : rq0x; logic [3:0] gt0; assign gt0 = pk0 & (~pk0 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk0 <= '1; else begin if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic tg1; logic [2:0] sy1; logic [3:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if ((|gt0)) tg1 <= ~tg1; end always @(posedge clk) if ((|gt0)) hd1 <= gt0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic [3:0] a2 [2]; logic signed [3:0] b2 [2]; logic [15:0] ac2 [2]; logic signed [19:0] s2;
  for (genvar g=0;g<2;g++) begin : mac2 assign a2[g] = cq1[(g*4) % 1 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac2[g] <= '1; else begin if ((^sy1[2:1]) & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] + (a2[g] * b2[g]); end end
  assign s2 = ac2[0] + ac2[1];
  typedef enum logic [1:0] {I3, L3, X3, D3} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if ((|gt0)) ns3 = L3; L3: ns3 = en2 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [3:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= gt0; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [3:0] gq4; for (genvar g=0;g<4;g++) begin : cg4 logic l; wire gc; always_latch if (!clk) l = (^sy1[2:1]) | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq4[g*1 +: 1] <= g; else gq4[g*1 +: 1] <= cq1[g*1 +: 1] + 1; end
  logic [1:0] pv5; logic [1:0][19:0] pd5; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv5 <= 0; end else pv5 <= pv5 << 1 | (|s2[1:0]); end always @(posedge clk) pd5 <= {pd5[0:0], 20'(s2)};
  wire [19:0] nmq5 = pd5[1];
  logic [1:0] pv6; logic [1:0][3:0] pd6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv6 <= 0; end else if (en0) pv6 <= pv6 << 1 | go3; end always @(posedge clk) if (en0) pd6 <= {pd6[0:0], 4'(fd3)};
  wire [3:0] nmq6 = pd6[1];
  logic [2:0] pv7; logic [3:0] pd7 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv7 <= 0; else begin if (en1) pv7 <= {pv7[1:0], (^sy1[2:1])}; end always @(posedge clk) if (en1) begin pd7[0] <= gq4; for (int j=1;j<3;j++) pd7[j] <= pd7[j-1]; end
  wire [3:0] nmq7 = pd7[2];
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = (^sy1[2:1]); always_ff @(posedge clk) od1 <= cq1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = (^sy1[2:1]); always_ff @(posedge clk) od3 <= gq4;
  assign ov4 = pv6[1]; assign od4 = nmq6;
  assign ov5 = pv7[2]; always_ff @(posedge clk) od5 <= nmq7;
  assign ov6 = pv7[2]; assign od6 = nmq7;
endmodule
