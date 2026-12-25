module k04(input [2:0] a, output reg signed [31:0] t, output reg signed [31:0] u, input clk);
  reg signed [31:0] x, y;
  always_comb begin
    case (a) 3'd0: begin x = 32'sh80000000; y = -1; end 3'd1: begin x = 100; y = 7; end 3'd2: begin x = -100; y = 7; end 3'd3: begin x = 32'sh80000000; y = 3; end default: begin x = 1; y = 0; end endcase
    t = x / y; u = x % y;
    if (a[2] && x > y) t = t + u; else if (a == 5) t = u - 3; else if (a == 6) t = x * y;
  end
endmodule
