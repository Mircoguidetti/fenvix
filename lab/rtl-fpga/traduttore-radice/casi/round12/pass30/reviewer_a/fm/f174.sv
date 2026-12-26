module f174(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin {f[4:3], f[2:0]} = x + 5'd1; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) begin t[4:1] = x[3:0]; t[0:0] = ~x[0:0]; end else t = x + 1; g = f(t, e); end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) o[i] = x[i] ^ e; 2'd1: begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = 0; endcase endtask
  reg [4:0] h;
  assign w = (f(a,1'b1) > 5'd9);
  always @(posedge clk) begin y <= g(q,b[0]) / 3; z <= $signed(g(a ^ q,b[0])); k(f(~a,b[1]), b[1], h); q <= h >> 1; end
endmodule
