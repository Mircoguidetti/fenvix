module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [4:0] od0,
  output logic ov1,
  output logic [4:0] od1,
  output logic ov2,
  output logic [4:0] od2,
  output logic ov3,
  output logic [4:0] od3,
  output logic ov4,
  output logic [3:0] od4,
  output logic ov5,
  output logic [3:0] od5);
  logic [4:0] mk0; wire [4:0] rq0x = in0[4:0]; wire [4:0] hi0 = rq0x & mk0; wire [4:0] pk0 = |hi0 ? hi0 : rq0x; logic [4:0] gt0; assign gt0 = pk0 & -pk0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk0 <= '1; else begin if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic [2:0] lz1; logic [4:0] nn1; wire [4:0] nx1 = gt0[4:0]; always_comb begin lz1 = 5; for (int j=0;j<5;j++) if (nx1[j]) lz1 = 4-j; end assign nn1 = nx1 << lz1 >> cfg[1:0];
  typedef enum logic [1:0] {I3, L3, X3, D3} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; priority case (cs3) I3: if ((|gt0)) ns3 = L3; L3: ns3 = en2 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge clk) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [4:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= gt0; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [3:0] gq5; for (genvar g=0;g<2;g++) begin : cg5 logic l; wire gc; always_latch if (!clk) l = (|gt0) | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq5[g*2 +: 2] <= g; else gq5[g*2 +: 2] <= gt0[g*2 +: 2] + 1; end
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = (|gt0); assign od1 = nn1;
  assign ov2 = (|gt0); assign od2 = gt0;
  assign ov3 = go3; assign od3 = fd3;
  assign ov4 = (|gt0); always_ff @(posedge clk) od4 <= gq5;
  assign ov5 = (|gt0); assign od5 = gq5;
endmodule
