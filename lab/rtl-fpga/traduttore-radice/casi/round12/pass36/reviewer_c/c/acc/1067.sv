module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [63:0] od2);
  typedef enum logic [3:0] {I0=1, L0=2, X0=4, D0=8} st0_t; st0_t cs0, ns0; logic [7:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en2 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[7:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always @(posedge clk) if (~rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [8:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  typedef struct packed { logic signed [0:0] x; logic signed [3:0] y; logic [3:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv0) p1 <= {p1[0], t1'(in0)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y + p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [3:0] pv2; logic [63:0] pd2 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin pv2 <= {pv2[2:0], iv1}; end always @(posedge clk) begin pd2[0] <= in1; for (int j=1;j<4;j++) pd2[j] <= pd2[j-1]; end
  wire [63:0] nmq2 = pd2[3];
  logic [3:0] lz3; logic [8:0] nn3; wire [8:0] nx3 = o1[8:0]; always_comb begin lz3 = 9; for (int j=0;j<9;j++) if (nx3[j]) lz3 = 8-j; end assign nn3 = nx3 << lz3 >> cfg[1:0];
  typedef enum logic [2:0] {I4=3, L4=5, X4=0, D4=6} st4_t; st4_t cs4, ns4; logic [3:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; unique case (cs4) I4: if (pv2[3]) ns4 = L4; L4: ns4 = en0 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[3:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge clk) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [63:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= nmq2; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  assign ov0 = go0; always_ff @(posedge clk) od0 <= fd0;
  assign ov1 = pv2[3]; assign od1 = nmq2;
  assign ov2 = go4; always_ff @(posedge clk) od2 <= fd4;
endmodule
