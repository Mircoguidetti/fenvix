module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [31:0] in0,
  input logic iv1,
  input logic signed [71:0] in1,
  input logic iv2,
  input logic [15:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [71:0] od1,
  output logic ov2,
  output logic [71:0] od2,
  output logic ov3,
  output logic [71:0] od3,
  output logic ov4,
  output logic [71:0] od4);
  logic [71:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always @(*) if (~clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*18 +: 18] <= g; else gq0[g*18 +: 18] <= in1[g*18 +: 18] ; end
  typedef enum logic [1:0] {I1, L1, X1, D1} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if (iv1) ns1 = L1; L1: ns1 = en0 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [71:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= gq0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic [1:0] pv2; logic [1:0][71:0] pd2; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv2 <= 0; end else if (en2) pv2 <= pv2 << 1 | go1; end always @(posedge clk) if (en2) pd2 <= {pd2[0:0], 72'(fd1)};
  wire [71:0] nmq2 = pd2[1];
  typedef enum logic [2:0] {I3=3, L3=5, X3=0, D3=6} st3_t; st3_t cs3, ns3; logic [3:0] ct3; logic go3; always_comb begin ns3 = cs3; go3 = 1'b0; unique case (cs3) I3: if (pv2[1]) ns3 = L3; L3: ns3 = en2 ? X3 : L3; X3: begin go3 = 1; if (ct3 == cfg[3:0]) ns3 = D3; end D3: ns3 = I3; default: ns3 = I3; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs3 <= I3; else begin cs3 <= ns3; end always @(posedge clk) if (cs3 == I3) ct3 <= 0; else if (go3) ct3 <= ct3 + 1; logic [71:0] fd3; always @(posedge clk) if (cs3 inside {I3, L3}) fd3 <= nmq2; else if (go3) fd3 <= {fd3[0], fd3} >> 1;
  logic [3:0] pv4; logic [71:0] pd4 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv4 <= 0; else begin pv4 <= {pv4[2:0], go1}; end always @(posedge clk) begin pd4[0] <= fd1; for (int j=1;j<4;j++) pd4[j] <= pd4[j-1]; end
  wire [71:0] nmq4 = pd4[3];
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = go1; assign od1 = fd1;
  assign ov2 = pv2[1]; always_ff @(posedge clk) od2 <= nmq2;
  assign ov3 = pv4[3]; assign od3 = nmq4;
  assign ov4 = pv4[3]; always_ff @(posedge clk) od4 <= nmq4;
endmodule
