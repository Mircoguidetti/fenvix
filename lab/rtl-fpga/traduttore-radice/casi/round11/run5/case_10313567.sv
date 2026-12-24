
module case_10313567(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [2:0] p);
  reg [5:0] ram1 [0:7]; wire [2:0] ram1_a = (sel ? e : e); wire [2:0] ram1_b = e; wire [5:0] ram1_d = (e | 6'h2a); wire [5:0] ram1_e = (d - 6'd0); reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk2) begin if (en) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (e[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk) begin if (en) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (e[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  wire b3 = sel;
  reg [5:0] q4 = 6'd0;
  always_ff @(posedge clk2 iff (d[1] | en)) q4 <= (((sel | en) & b3) ? q4 : e);
  reg [5:0] t5; always @(posedge clk) t5 = (t5 ^ 6'd63);
  reg [5:0] q6 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd63; else if ($rose(q4[5])) q6 <= q6 + 1;
  reg [5:0] q7;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd5; else if (!rst_n) q7 <= 6'd5; else if (en) q7 <= (d ^ 6'h2a);
  assign o = {rd2, q4, t5, q6, q7}; assign p = {en, sel, b3};
endmodule
