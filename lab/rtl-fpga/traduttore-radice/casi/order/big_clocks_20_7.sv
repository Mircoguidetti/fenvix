module big_clocks_20_7(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [149:0] o, output [7:0] p);
  reg [5:0] s1; 
  reg [5:0] q2;
  wire [5:0] w5 = s1;
  wire r6 = rst_n & q2[1];
  wire b7 = (en | en);
  wire b12 = w5[5];
  reg div15; always @(posedge clk or negedge r6) if (!r6) div15 <= 0; else div15 <= ~div15;
  reg [5:0] l18; always_latch if (!rst_n) l18 = 6'd63; else if (div15 & ((q2[4] | (b7 ^ q2[1])) & (~b12))) l18 = (q2 - d);
  reg [5:0] s21; always @(l18) s21 = l18 + d;
endmodule
