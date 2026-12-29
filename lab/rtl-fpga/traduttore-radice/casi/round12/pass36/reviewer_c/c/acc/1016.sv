module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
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
  output logic [7:0] od3);
  logic [7:0] mk0; wire [7:0] rq0x = in1[7:0]; wire [7:0] hi0 = rq0x & mk0; wire [7:0] pk0 = |hi0 ? hi0 : rq0x; logic [7:0] gt0; assign gt0 = pk0 & (~pk0 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk0 <= '1; end else if (iv1 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  typedef enum logic [1:0] {I1, L1, X1, D1} st1_t; st1_t cs1, ns1; logic [7:0] ct1; logic go1; always_comb begin ns1 = cs1; go1 = 1'b0; unique case (cs1) I1: if ((|gt0)) ns1 = L1; L1: ns1 = en1 ? X1 : L1; X1: begin go1 = 1; if (ct1 == cfg[7:0]) ns1 = D1; end D1: ns1 = I1; default: ns1 = I1; endcase end always @(posedge clk) if (~rst_n) cs1 <= I1; else begin cs1 <= ns1; end always @(posedge clk) if (cs1 == I1) ct1 <= 0; else if (go1) ct1 <= ct1 + 1; logic [7:0] fd1; always @(posedge clk) if (cs1 inside {I1, L1}) fd1 <= gt0; else if (go1) fd1 <= {fd1[0], fd1} >> 1;
  logic tg2; logic [2:0] sy2; logic [7:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if ((|gt0)) tg2 <= ~tg2; end always @(posedge clk) if ((|gt0)) hd2 <= gt0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  assign ov0 = (|gt0); always_ff @(posedge clk) od0 <= gt0;
  assign ov1 = go1; always_ff @(posedge clk) od1 <= fd1;
  assign ov2 = (^sy2[2:1]); always_ff @(posedge clk) od2 <= cq2;
  assign ov3 = (^sy2[2:1]); always_ff @(posedge clk) od3 <= cq2;
endmodule
