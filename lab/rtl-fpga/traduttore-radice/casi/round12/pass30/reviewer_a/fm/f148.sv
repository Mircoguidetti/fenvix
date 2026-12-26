module f148(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; begin {f[69:45], f[44:0]} = x + 70'd4; end endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin case (x[1:0]) 2'd0: for (i = 0; i < 70; i = i + 1) t[i] = ^(x >> i); 2'd1: for (i = 0; i < 70; i = i + 1) t[i] = x[i] ^ e; default: t = ~x; endcase g = f(t, e); end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; case (x[1:0]) 2'd0: begin {o[69:2], o[1:0]} = x + 70'd6; end 2'd1: begin o[0] = ^x; for (i = 1; i < 70; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = x; endcase endtask
  reg [69:0] h;
  assign w = g(a,b[1]) % 7;
  always @(posedge clk) begin y <= g(~a,b[1]) + 1; z <= f(q,b[1]) >> b[1:0]; k(g(a ^ q,b[1]), b[1], h); q <= h + 1; end
endmodule
