module A2b_maschera(input clk, input [3:0] a, input [3:0] b, output reg [4:0] n, output reg any, output reg last);
  // maschera a 8 bit di cui se ne usano 4: any prima, poi si toglie il primo
  reg [7:0] m; integer i;
  always @* begin m[3:0] = a & b; any = |m; n = 0; for (i = 0; i < 4; i = i + 1) if (m[i]) n = n + 1; m[0] = 0; last = |m; end
endmodule
