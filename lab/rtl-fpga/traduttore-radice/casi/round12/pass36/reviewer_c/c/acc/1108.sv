module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic signed [127:0] in1,
  input logic iv2,
  input logic [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2);
  logic [2:0][71:0] m0;
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 3; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en0 & ne0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 2 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 2 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in0;
  wire [71:0] nmq0 = m0[rp0];
  (* ram_style = "block" *) logic [7:0] sm1 [16]; logic [3:0] wa1, ra1; logic [7:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv2) wa1 <= wa1 + 1; end
  assign ra1 = cfg[6:3] ^ wa1;
  always @(posedge clk) begin if (iv2) sm1[wa1] = in2; rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  typedef enum logic [3:0] {I2=1, L2=2, X2=4, D2=8} st2_t; st2_t cs2, ns2; logic [7:0] ct2; logic go2; always_comb begin ns2 = cs2; go2 = 1'b0; case (cs2) I2: if (^rq1) ns2 = L2; L2: ns2 = en2 ? X2 : L2; X2: begin go2 = 1; if (ct2 == cfg[7:0]) ns2 = D2; end D2: ns2 = I2; default: ns2 = I2; endcase end always @(posedge clk) if (~rst_n) cs2 <= I2; else begin cs2 <= ns2; end always @(posedge clk) if (cs2 == I2) ct2 <= 0; else if (go2) ct2 <= ct2 + 1; logic [7:0] fd2; always @(posedge clk) if (cs2 inside {I2, L2}) fd2 <= rq1; else if (go2) fd2 <= {fd2[0], fd2} >> 1;
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = go2; assign od1 = fd2;
  assign ov2 = go2; assign od2 = fd2;
endmodule
