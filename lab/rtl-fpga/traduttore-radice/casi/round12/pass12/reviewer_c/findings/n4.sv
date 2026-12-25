module n4(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic [1:0][3:0] p [128]; struct packed {logic [3:0] a; logic [7:0] b;} s [4];
  always_ff @(posedge clk) for (int i = 0; i < 128; i++) begin p[i][i&1] <= p[i][(i+1)&1] ^ d[3:0]; s[i%4].b <= s[(i+1)%4].b + d; end
  assign y = p[k]; assign z = s[k%4].b;
endmodule
