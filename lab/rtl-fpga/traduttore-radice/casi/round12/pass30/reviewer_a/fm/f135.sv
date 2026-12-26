module f135(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function automatic [39:0] f(input [39:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[39:19], f[18:0]} = x + 40'd1; end 2'd1: begin {f[39:19], f[18:0]} = x + 40'd0; end default: f = ~x; endcase endfunction
  function automatic [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: t = x + 1; endcase g = ~t; end endfunction
  task automatic k(input [39:0] x, input e, output [39:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); default: o = x; endcase endtask
  reg [39:0] h;
  assign w = g(a,b[1]) * 3;
  always @(posedge clk) begin y <= (f(~a,1'b1) == g(a,b[0])); z <= (f(~a,1'b1) > 40'd9); k(a, b[1], h); q <= h + 1; end
endmodule
