module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic iv1,
  input logic signed [3:0] in1,
  input logic iv2,
  input logic [127:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  logic [3:0] mk0; wire [3:0] rq0x = in0[3:0]; wire [3:0] hi0 = rq0x & mk0; wire [3:0] pk0 = |hi0 ? hi0 : rq0x; logic [3:0] gt0; assign gt0 = pk0 & (~pk0 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk0 <= '1; end else if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic tg1; logic [2:0] sy1; logic [3:0] hd1, cq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg1 <= 0; else begin if (iv1) tg1 <= ~tg1; end always @(posedge clk) if (iv1) hd1 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy1 <= 0; else begin sy1 <= {sy1[1:0], tg1}; end always @(posedge clk) if (^sy1[2:1]) cq1 <= hd1;
  logic [3:0] gq2; for (genvar g=0;g<1;g++) begin : cg2 logic l; wire gc; always @(*) if (~clk) l = (|gt0) | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*4 +: 4] <= g; else gq2[g*4 +: 4] <= gt0[g*4 +: 4] + 1; end
  logic [4:0][3:0] m3;
  logic [2:0] wp3, rp3; logic [3:0] n3; wire full3 = n3 == 5; wire ne3 = n3 != 0; wire pu3 = (|gt0) & ~full3; wire po3 = en0 & ne3;
  always @(posedge clk) if (~rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 == 4 ? '0 : wp3 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 4 ? '0 : rp3 + 1'b1; end
  always @(posedge clk) if (~rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge clk) if (pu3) m3[wp3] <= gt0;
  wire [3:0] nmq3 = m3[rp3];
  typedef enum logic [3:0] {I4=1, L4=2, X4=4, D4=8} st4_t; st4_t cs4, ns4; logic [3:0] ct4; logic go4; always_comb begin ns4 = cs4; go4 = 1'b0; unique case (cs4) I4: if ((|gt0)) ns4 = L4; L4: ns4 = en1 ? X4 : L4; X4: begin go4 = 1; if (ct4 == cfg[3:0]) ns4 = D4; end D4: ns4 = I4; default: ns4 = I4; endcase end always @(posedge clk) if (~rst_n) cs4 <= I4; else begin cs4 <= ns4; end always @(posedge clk) if (cs4 == I4) ct4 <= 0; else if (go4) ct4 <= ct4 + 1; logic [3:0] fd4; always @(posedge clk) if (cs4 inside {I4, L4}) fd4 <= gq2; else if (go4) fd4 <= {fd4[0], fd4} >> 1;
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = ne3; always_ff @(posedge clk) od1 <= nmq3;
  assign ov2 = ne3; assign od2 = nmq3;
  assign ov3 = ne3; assign od3 = nmq3;
endmodule
