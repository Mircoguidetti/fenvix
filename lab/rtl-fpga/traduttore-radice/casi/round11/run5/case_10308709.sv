
module case_10308709(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [1:0] p);
  reg [5:0] m1; always @(posedge clk2) if ((~sel)) m1 <= e; always @(posedge clk) if (en) m1 <= (e - 6'd63);
  wire [5:0] w2 = e;
  localparam [5:0] t3 [0:7] = '{6'd0, 6'd63, 6'd5, 6'd0, 6'd5, 6'd5, 6'd5, 6'd63};
  reg [5:0] q4; always @(posedge clk2) q4 <= t3[((w2) / m1) & 7];
  function [5:0] t5(input [5:0] x); case (x) 0: t5 = 6'd0; 1: t5 = 6'd0; 2: t5 = 6'd5; 3: t5 = 6'd5; 4: t5 = 6'h2a; 5: t5 = 6'h2a; default: t5 = 0; endcase endfunction
  reg [5:0] q6; always @(posedge clk) q6 <= t5((m1) / q4);
  reg [5:0] t7; always @(posedge clk) t7 = (t7 + e);
  reg [5:0] t8; always @(posedge clk) t8 = t8;
  reg hold10; always @* if (!clk) hold10 = sel; wire gclk9 = clk & hold10;
  reg [5:0] q11;
  always_ff @(posedge clk iff en) q11 <= m1;
  assign o = {m1, w2, q4, q6, t7, t8, q11}; assign p = {en, sel};
endmodule
