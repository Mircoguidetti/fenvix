module gi_1_124(input clk, input signed [1:0] i, input [3:0] d, output [39:0] o);
  reg [3:0] m [15:0];
  integer j; initial for (j = 0; j <= 15; j = j + 1) m[j] = 0;
  always @(posedge clk) m[i] <= d;
  assign o = (m[0] << 0) ^ (m[1] << 3) ^ (m[2] << 6) ^ (m[3] << 9) ^ (m[4] << 12) ^ (m[5] << 15) ^ (m[6] << 18) ^ (m[7] << 21) ^ (m[8] << 24) ^ (m[9] << 27) ^ (m[10] << 2) ^ (m[11] << 5) ^ (m[12] << 8) ^ (m[13] << 11) ^ (m[14] << 14) ^ (m[15] << 17);
endmodule
