module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic iv1,
  input logic [8:0] in1,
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
  output logic [4:0] od3);
  logic [4:0] mk0; wire [4:0] rq0x = in0[4:0]; wire [4:0] hi0 = rq0x & mk0; wire [4:0] pk0 = |hi0 ? hi0 : rq0x; logic [4:0] gt0; always_comb begin gt0 = '0; for (int j=4;j>=0;j--) if (pk0[j]) gt0 = 5'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk0 <= '1; else begin if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  typedef enum logic [3:0] {I1=1, L1=2, X1=4, D1=8} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; priority case (cs1) I1: if (iv0) ns1 = L1; L1: ns1 = en2 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [23:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= in0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  (* ram_style = "block" *) logic [4:0] sm3 [15:0]; logic [3:0] wa3, ra3; logic [4:0] rq3, r23;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa3 <= 0; end else if ((|gt0)) wa3 <= wa3 + 1; end
  assign ra3 = cfg[6:3];
  always @(posedge clk) begin if ((|gt0)) sm3[wa3] = gt0; rq3 <= sm3[ra3]; end
  always @(posedge clk) r23 <= rq3;
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = (|gt0); assign od1 = gt0;
  assign ov2 = (|gt0); assign od2 = rq3;
  assign ov3 = (|gt0); assign od3 = rq3;
endmodule
