module f129(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin begin f[36:22] = x[14:0]; f[21:0] = ~x[21:0]; end if (e) begin f[36:8] = x[28:0]; f[7:0] = ~x[7:0]; end end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin if (e) begin t[36:18] = x[18:0]; t[17:0] = ~x[17:0]; end else t = ~x; g = t ^ (t >> 1); end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; begin begin {o[36:9], o[8:0]} = x + 37'd1; end if (e) begin o[0] = ^x; for (i = 1; i < 37; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [36:0] h;
  assign w = -g(a,b[1]);
  always @(posedge clk) begin y <= {4'd0, f(a ^ q,1'b1)}; z <= (b[0] ? f(~a,1'b1) : a); k(a, b[1], h); q <= h >> 1; end
endmodule
