module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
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
  output logic [4:0] od3,
  output logic ov4,
  output logic [3:0] od4,
  output logic ov5,
  output logic [7:0] od5,
  output logic ov6,
  output logic [7:0] od6);
  logic [7:0] mk0; wire [7:0] rq0x = in0[7:0]; wire [7:0] hi0 = rq0x & mk0; wire [7:0] pk0 = |hi0 ? hi0 : rq0x; logic [7:0] gt0; assign gt0 = pk0 & (~pk0 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk0 <= '1; end else if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic tg1; logic [2:0] sy1; logic [7:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv0) tg1 <= ~tg1; end always @(posedge clk) if (iv0) hd1 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  typedef struct packed { logic signed [1:0] x; logic [4:0] y; logic signed [0:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge clk) begin if ((^sy1[2:1])) p2 <= {p2[0], t2'(cq1)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y * p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  typedef enum logic [3:0] {I3=1, L3=2, X3=4, D3=8} st3_t; st3_t cs3, ns3; logic [4:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; priority case (cs3) I3: if ((^sy1[2:1])) ns3 = L3; L3: ns3 = en0 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[4:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs3 <= I3; end else cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [7:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= cq1; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [4:0] mk4; wire [4:0] rq4x = cq1[4:0]; wire [4:0] hi4 = rq4x & mk4; wire [4:0] pk4 = |hi4 ? hi4 : rq4x; logic [4:0] gt4; always_comb begin gt4 = '0; for (int j=4;j>=0;j--) if (pk4[j]) gt4 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk4 <= '1; end else if ((^sy1[2:1]) & |gt4) mk4 <= ~(gt4 | (gt4 - 1)); end
  logic [3:0] gq5; for (genvar g=0;g<2;g++) begin : cg5 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= (|gt4) & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq5[g*2 +: 2] <= gt4[g*2 +: 2] ^ gq5[g*2 +: 2]; end
  logic [7:0] mk6; wire [7:0] rq6x = fd3[7:0]; wire [7:0] hi6 = rq6x & mk6; wire [7:0] pk6 = |hi6 ? hi6 : rq6x; logic [7:0] gt6; assign gt6 = pk6 & -pk6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk6 <= '1; end else if (go3 & |gt6) mk6 <= ~(gt6 | (gt6 - 1)); end
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = (^sy1[2:1]); assign od1 = cq1;
  assign ov2 = go3; assign od2 = fd3;
  assign ov3 = (|gt4); always_ff @(posedge clk) od3 <= gt4;
  assign ov4 = (|gt4); always_ff @(posedge clk) od4 <= gq5;
  assign ov5 = (|gt6); always_ff @(posedge clk) od5 <= gt6;
  assign ov6 = (|gt6); assign od6 = gt6;
endmodule
