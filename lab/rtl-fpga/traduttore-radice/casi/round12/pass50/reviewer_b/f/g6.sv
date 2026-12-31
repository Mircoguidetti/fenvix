module g6(input clk, input [7:0] a, input [3:0] n, output reg [7:0] y, output reg [15:0] z, output reg [7:0] c, output reg [31:0] cnt);
  function [7:0] f(input [3:0] x, input signed [7:0] k); f = x * k; endfunction function signed [15:0] g(input signed [7:0] x); g = x - 1; endfunction
  task inc(inout [7:0] q, input [7:0] by, output [7:0] was); begin was = q; q = q + by; end endtask reg [7:0] w;
  initial begin y = 8'h5a; z = 16'h1234; c = 3; cnt = 0; end
  always @(posedge clk) begin y <= f(a, -8'sd3); z <= g(a) + f(a[7:0], n); inc(c, a, w); cnt <= {w, c, f(n, w), 8'h1}; end
endmodule
