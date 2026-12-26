module f42(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[10:4] = x[6:0]; f[3:0] = ~x[3:0]; end 2'd1: begin f[10:2] = x[8:0]; f[1:0] = ~x[1:0]; end default: for (i = 0; i < 11; i = i + 1) f[i] = ^(x >> i); endcase endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin for (i = 0; i < 11; i = i + 1) t[i] = x[10-i]; g = t ^ (t >> 1); end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; begin o[10:9] = x[1:0]; o[8:0] = ~x[8:0]; end endtask
  reg [10:0] h;
  assign w = {g(~a,b[1]), b};
  always @(posedge clk) begin y <= (f(a ^ q,b[0]) > 11'd9); z <= g(a,b[1]) * 3; k(a, b[1], h); q <= h + 1; end
endmodule
