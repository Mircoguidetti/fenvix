module mid_6032(input clk, input [0:0] a, b, c, input [2:0] e, output logic [0:0] y0, y1, y2);
  logic [0:0] s [2][3];
  wire [0:0] w0 = e[0] & e[1] ? c : s[0][1];
  wire [0:0] w1 = w0 + s[0][2];
  always_comb begin for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) s[i][j] = a; s[0][2] = a ^ b; s[0][2] = w1; end
  assign y0 = w0;
  always_ff @(posedge clk) y1 <= w0;
  always_ff @(posedge clk) y2 <= s[1][0];
endmodule
