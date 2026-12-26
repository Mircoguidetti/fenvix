module f125(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[23:12] = x[11:0]; f[11:0] = ~x[11:0]; end 2'd1: begin f[23:20] = x[3:0]; f[19:0] = ~x[19:0]; end default: f = x + 1; endcase endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; g = t ^ (t >> 1); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin {o[23:21], o[20:0]} = x + 24'd1; end if (e) begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [23:0] h;
  assign w = f(q,b[0]) >> 1;
  always @(posedge clk) begin y <= f(a,b[0]) >> b[1:0]; z <= -g(q,b[0]); k(f(q,1'b1), b[1], h); q <= h >> 1; end
endmodule
