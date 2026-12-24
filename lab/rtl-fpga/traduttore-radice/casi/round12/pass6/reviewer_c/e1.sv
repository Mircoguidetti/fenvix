module e1(input clk, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + x; f = g ^ x; endfunction
  always @(posedge clk) begin
    y <= g + f(a);
    z <= f(b) + g;
  end
endmodule
