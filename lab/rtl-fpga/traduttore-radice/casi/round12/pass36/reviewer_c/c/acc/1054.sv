module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [127:0] od2,
  output logic ov3,
  output logic [127:0] od3);
  typedef struct packed { logic signed [36:0] x; logic signed [72:0] y; logic signed [17:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y + p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [4:0] lz1; logic [27:0] nn1; wire [27:0] nx1 = o0[27:0]; always_comb begin lz1 = '0; for (int j=27;j>=0;j--) begin if (nx1[j]) break; lz1 = lz1 + 1; end end assign nn1 = nx1 << lz1;
  typedef struct packed { logic [29:0] x; logic [73:0] y; logic [23:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge clk) begin if (iv0) p2 <= {p2[0], t2'(o0)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y * p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  typedef enum logic [3:0] {I3=1, L3=2, X3=4, D3=8} st3_t; st3_t cs3, ns3; logic [4:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; case (cs3) I3: if (iv0) ns3 = L3; L3: ns3 = en2 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[4:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always @(posedge clk) if (~rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [127:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= o2; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  typedef struct packed { logic signed [8:0] x; logic [91:0] y; logic signed [26:0] z; } t4; t4 [1:0] p4; t4 o4; always_ff @(posedge clk) begin if (go3) p4 <= {p4[0], t4'(fd3)}; o4.x <= p4[1].x + p4[0].y; o4.y <= p4[cfg[0]].y + p4[0].x; o4.z <= p4[0].x > p4[1].z ? p4[1].z : -p4[0].y; end
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= o0;
  assign ov1 = iv0; assign od1 = nn1;
  assign ov2 = go3; assign od2 = o4;
  assign ov3 = go3; always_ff @(posedge clk) od3 <= o4;
endmodule
