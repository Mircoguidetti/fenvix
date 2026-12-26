module f121(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; begin begin f[10:10] = x[0:0]; f[9:0] = ~x[9:0]; end if (e) begin f[10:6] = x[4:0]; f[5:0] = ~x[5:0]; end end endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin case (x[1:0]) 2'd0: begin t[10:7] = x[3:0]; t[6:0] = ~x[6:0]; end 2'd1: for (i = 0; i < 11; i = i + 1) t[i] = ^(x >> i); default: t = ~x; endcase g = t; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; begin begin {o[10:6], o[5:0]} = x + 11'd7; end if (e) begin o[10:3] = x[7:0]; o[2:0] = ~x[2:0]; end end endtask
  reg [10:0] h;
  assign w = g(~a,b[1]) - g(q,b[0]);
  always @(posedge clk) begin y <= f(q,b[0]); z <= ^f(a ^ q,b[1]); k(f(q,1'b1), b[1], h); q <= h >> 1; end
endmodule
