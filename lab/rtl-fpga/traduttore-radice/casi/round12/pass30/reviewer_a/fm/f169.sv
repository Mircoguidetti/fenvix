module f169(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function automatic [36:0] f(input [36:0] x, input e); integer i; if (e) for (i = 0; i < 37; i = i + 1) f[i] = ^(x >> i); else f = x + 1; endfunction
  function automatic [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin begin t[36:5] = x[31:0]; t[4:0] = ~x[4:0]; end if (e) for (i = 0; i < 37; i = i + 1) t[i] = ^(x >> i); end g = t << 1; end endfunction
  task automatic k(input [36:0] x, input e, output [36:0] o); integer i; begin o[36:29] = x[7:0]; o[28:0] = ~x[28:0]; end endtask
  reg [36:0] h;
  assign w = f(a,1'b1) >> b[1:0];
  always @(posedge clk) begin y <= g(a,b[1]) % 7; z <= (g(~a,b[0]) > 37'd9); k(q, b[1], h); q <= h; end
endmodule
