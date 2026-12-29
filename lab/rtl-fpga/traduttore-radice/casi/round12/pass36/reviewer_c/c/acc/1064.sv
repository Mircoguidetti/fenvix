module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [31:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [31:0] od2);
  logic [1:0][31:0] m0;
  logic [0:0] wp0, rp0; logic [1:0] n0; wire full0 = n0 == 2; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en1 & ne0;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp0 <= 0; end else if (pu0) wp0 <= wp0 == 1 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp0 <= 0; end else if (po0) rp0 <= rp0 == 1 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n0 <= '0; end else n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in0;
  wire [31:0] nmq0 = m0[rp0];
  (* ram_style = "block" *) logic [31:0] sm1 [7:0]; logic [2:0] wa1, ra1; logic [31:0] rq1, r21;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa1 <= 0; else begin if (iv0) wa1 <= wa1 + 1; end
  assign ra1 = cfg[5:3];
  always @(posedge clk) begin if (iv0) begin if (cfg[0]) sm1[wa1][7:0] <= in0[7:0]; if (cfg[1]) sm1[wa1][15:8] <= in0[15:8]; if (cfg[2]) sm1[wa1][23:16] <= in0[23:16]; if (cfg[3]) sm1[wa1][31:24] <= in0[31:24]; end if (en1) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  logic [4:0][31:0] m2;
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 5; wire ne2 = n2 != 0; wire pu2 = iv0 & ~full2; wire po2 = en2 & ne2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= n2 + pu2 - po2; end
  always @(posedge clk) if (pu2) m2[wp2] <= rq1;
  wire [31:0] nmq2 = m2[rp2];
  assign ov0 = ne0; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = ne2; assign od1 = nmq2;
  assign ov2 = ne2; assign od2 = nmq2;
endmodule
