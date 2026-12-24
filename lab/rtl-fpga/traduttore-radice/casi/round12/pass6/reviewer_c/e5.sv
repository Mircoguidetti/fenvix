module e5(input clk, input [7:0] a, input [2:0] b, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] g;
  function automatic logic f(input [7:0] x); g = g + x; f = g[0]; endfunction
  always @(posedge clk) begin
    if (a[7] && f(a)) y <= g; else z <= g;
    if (f(b) || a[6]) y <= g + 1;
    y[3:0] <= a[2] ? f(a) : g[3:0];
  end
endmodule
