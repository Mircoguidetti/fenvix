module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [63:0] od2);
  typedef enum logic [1:0] {I0, L0, X0, D0} st0_t; st0_t cs0, ns0; logic [7:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; case (cs0) I0: if (iv1) ns0 = L0; L0: ns0 = en0 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[7:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs0 <= I0; end else cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [63:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in1; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [63:0] gq1; for (genvar g=0;g<1;g++) begin : cg1 logic l; wire gc; always_latch if (!clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*64 +: 64] <= g; else gq1[g*64 +: 64] <= in1[g*64 +: 64] ^ gq1[g*64 +: 64]; end
  typedef struct packed { logic signed [30:0] x; logic signed [13:0] y; logic [18:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge clk) begin if (iv1) p2 <= {p2[0], t2'(gq1)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y >>> p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  typedef struct packed { logic signed [24:0] x; logic signed [34:0] y; logic [3:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (iv1) p3 <= {p3[0], t3'(gq1)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y * p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = iv1; assign od1 = o2;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= o3;
endmodule
