module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic [63:0] in1,
  input logic iv2,
  input logic signed [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3);
  (* ram_style = "block" *) logic [71:0] sm0 [16]; logic [3:0] wa0, ra0; logic [71:0] rq0, r20;
  always @(posedge clk) if (~rst_n) wa0 <= 0; else begin if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3];
  always @(posedge clk) if (iv0) begin if (cfg[0]) sm0[wa0][8:0] <= in0[8:0]; if (cfg[1]) sm0[wa0][17:9] <= in0[17:9]; if (cfg[2]) sm0[wa0][26:18] <= in0[26:18]; if (cfg[3]) sm0[wa0][35:27] <= in0[35:27]; if (cfg[4]) sm0[wa0][44:36] <= in0[44:36]; if (cfg[5]) sm0[wa0][53:45] <= in0[53:45]; if (cfg[6]) sm0[wa0][62:54] <= in0[62:54]; if (cfg[7]) sm0[wa0][71:63] <= in0[71:63]; end always @(posedge clk) if (en0) rq0 <= sm0[ra0];
  always @(posedge clk) r20 <= rq0;
  logic [3:0] pv1; logic [3:0][7:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else if (en2) pv1 <= pv1 << 1 | iv2; end always @(posedge clk) if (en2) pd1 <= {pd1[2:0], 8'(in2)};
  wire [7:0] nmq1 = pd1[3];
  logic [1:0] pv2; logic [7:0] pd2 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin if (en0) pv2 <= {pv2[0:0], pv1[3]}; end always @(posedge clk) if (en0) begin pd2[0] <= nmq1; for (int j=1;j<2;j++) pd2[j] <= pd2[j-1]; end
  wire [7:0] nmq2 = pd2[1];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= r20;
  assign ov1 = pv1[3]; assign od1 = nmq1;
  assign ov2 = pv2[1]; assign od2 = nmq2;
  assign ov3 = pv2[1]; assign od3 = nmq2;
endmodule
