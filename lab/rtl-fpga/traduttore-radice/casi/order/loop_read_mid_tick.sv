module loop_read_mid_tick(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [6:0] p);
  reg [5:0] m1;  
  reg a2 = 0; always @(posedge clk2) a2 = ~a2;
  integer i3; reg [5:0] q4, q5; always @(posedge clk) for (i3 = 0; i3 < 6; i3 = i3 + 1) q4[i3] <= m1[5 - i3]; always @(posedge clk) for (i3 = 0; i3 < 3; i3 = i3 + 1) q5[2 * i3] <= q4[i3];
  wire [3:0] k7;
  assign k7[1] = q5[0] & k7[0];
  assign k7[0] = a2 & sel;
  reg [2:0] a8_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a8_n = 0; else a8_n = a8_n + 1; wire a8 = a8_n[0];
  reg a9 = 0; always @(posedge a8 or negedge rst_n) if (!rst_n) a9 = 0; else if (k7[1]) a9 = ~a9;
  reg [5:0] q10;
  reg [5:0] q11 = 6'd63;
  always @(posedge a9) if (k7[1]) q11 <= (sel ? d : q10);
endmodule
