//C clk=2
module stfun(input clk, input [7:0] a, input e, output reg [7:0] q, output [7:0] y, output reg [3:0] n);
  reg [7:0] seen; 
  function [7:0] mx(input [7:0] x, y); begin if (x > y) mx = x; else mx = y; end endfunction
  task upd(input [7:0] x, output [7:0] o); reg [7:0] t; begin t = x ^ seen; o = t + 1; seen <= x; end endtask
  always @(posedge clk) begin : bb integer k; if (e) upd(a, q); n = 0; for (k = 0; k < 8; k = k + 1) if (a[k]) n = n + 1; end
  assign y = mx(a, q);
endmodule
