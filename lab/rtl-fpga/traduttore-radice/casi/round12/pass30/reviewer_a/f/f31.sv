module f31(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin {f[4:2], f[1:0]} = x + 5'd0; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) for (i = 0; i < 5; i = i + 1) t[i] = x[i] ^ e; else begin t[4:2] = x[2:0]; t[1:0] = ~x[1:0]; end g = t << 1; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; for (i = 0; i < 5; i = i + 1) o[i] = x[4-i]; endtask
  reg [4:0] h;
  assign w = g(q,b[0]) >> b[1:0];
  always @(posedge clk) begin y <= g(q,b[1]); z <= &f(~a,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
