module m10(input clk, input [7:0] d, input [7:0] g, output reg [3:0] q0, output reg q1, q2, q3, output reg [3:0] q4);
  typedef logic signed [7:0] t8;
  parameter t8 K = -8'sd3;
  wire t8 w = d; wire t8 v = g;
  function t8 id(input t8 z); id = z; endfunction
  sub10 u(.clk(clk), .x(w), .q(q3));
  always @(posedge clk) begin
    q0 <= w[7:4] / v[3:0];
    q1 <= K[7:4] > v[3:0];
    q2 <= $signed(w[7:4]) > v[3:0];
    q4 <= w[7:4] >>> v[1:0];
  end
endmodule
module sub10(input clk, input signed [7:0] x, output reg q);
  always @(posedge clk) q <= x[7:4] > x[3:0];
endmodule
