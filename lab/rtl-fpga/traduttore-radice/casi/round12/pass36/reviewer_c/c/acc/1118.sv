module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic [71:0] in1,
  input logic iv2,
  input logic [15:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2);
  logic [4:0] lz0; logic [15:0] nn0; wire [15:0] nx0 = in1[15:0]; always_comb begin lz0 = '0; for (int j=15;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = nx0 << lz0 >> cfg[1:0];
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = in2[15:0]; function automatic logic [4:0] fz1(input logic [15:0] x); fz1 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = nx1 << lz1 >> cfg[1:0];
  typedef enum logic [1:0] {I2, L2, X2, D2} st2_t; st2_t cs2, ns2; logic [3:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; unique case (cs2) I2: if (iv1) ns2 = L2; L2: ns2 = en0 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[3:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs2 <= I2; end else cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [15:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= nn0; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [7:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; case (cs3) I3: if (iv2) ns3 = L3; L3: ns3 = en1 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[7:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs3 <= I3; end else cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [15:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= nn1; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [4:0] lz4; logic [15:0] nn4; wire [15:0] nx4 = fd2[15:0]; function automatic logic [4:0] fz4(input logic [15:0] x); fz4 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz4 = fz4(nx4); assign nn4 = nx4 << lz4 >> cfg[1:0];
  assign ov0 = iv1; assign od0 = nn0;
  assign ov1 = go2; always_ff @(posedge clk) od1 <= fd2;
  assign ov2 = go2; always_ff @(posedge clk) od2 <= nn4;
endmodule
