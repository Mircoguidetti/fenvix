module f26(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; if (e) begin {f[23:20], f[19:0]} = x + 24'd8; end else for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin t[23:21] = x[2:0]; t[20:0] = ~x[20:0]; end g = f(t, e); end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin {o[23:23], o[22:0]} = x + 24'd3; end else for (i = 0; i < 24; i = i + 1) o[i] = x[23-i]; endtask
  reg [23:0] h;
  assign w = (f(~a,b[0]) == g(q,b[1]));
  always @(posedge clk) begin y <= f(a,1'b1) % 7; if (b[2]) z <= f(a,b[1]) * 3; k(q, b[1], h); q <= h + 1; end
endmodule
