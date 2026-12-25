module d03(input clk, input [2:0] a, output reg [15:0] t, output reg signed [39:0] u, output reg signed [7:0] v, output reg [79:0] w, output reg r);
  reg signed [15:0] x; reg signed [39:0] y; reg [79:0] k;
  always_comb begin
    case (a) 0: x = -5; 1: x = 16'sh8000; 2: x = 0; 3: x = 7; 4: x = -1; 5: x = 100; default: x = 16'sh7fff; endcase
    case (a) 0: y = -5; 1: y = 40'sh80_0000_0000; 2: y = 0; 3: y = -7; 4: y = -1; 5: y = 0; default: y = 40'sh7fff; endcase
    t = x / $signed(y[15:0]); u = y % x; v = x >>> a; k = {y, y} * x; w = k ^ {80{a[0]}}; r = ^y ^ (x < y[15:0]) ^ (x > $signed(y));
    u = u + (y >>> x[7:0]);
  end
endmodule
