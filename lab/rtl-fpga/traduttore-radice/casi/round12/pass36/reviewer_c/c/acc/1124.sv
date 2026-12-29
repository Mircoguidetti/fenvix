module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  logic [1:0][7:0] m0;
  logic [0:0] wp0, rp0; logic [1:0] n0; wire full0 = n0 == 2; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en0 & ne0;
  always @(posedge clk) if (~rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 1 ? '0 : wp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 + 1; end
  always @(posedge clk) if (~rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in1;
  wire [7:0] nmq0 = m0[rp0];
  typedef enum logic [3:0] {I1=1, L1=2, X1=4, D1=8} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; case (cs1) I1: if (ne0) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [7:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= nmq0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic signed [7:0] a2 [4]; logic [7:0] b2 [4]; logic signed [11:0] ac2 [4]; logic signed [15:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in1[(g*8) % 1 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac2[g] <= '0; else begin if (iv1 & en2) ac2[g] <= cfg[15] ? '0 : ac2[g] + ((a2[g] * b2[g]) >>> cfg[2:0]); end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<4;j=j+1) s2 = s2 + $signed(ac2[j]); end
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = go1; assign od1 = fd1;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= s2;
  assign ov3 = iv1; assign od3 = s2;
endmodule
