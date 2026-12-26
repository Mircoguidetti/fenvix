module f27(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 100; i = i + 1) f[i] = ^(x >> i); default: begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin case (x[1:0]) 2'd0: begin {t[99:24], t[23:0]} = x + 100'd3; end 2'd1: begin t[99:63] = x[36:0]; t[62:0] = ~x[62:0]; end default: for (i = 0; i < 100; i = i + 1) t[i] = x[i] ^ e; endcase g = ~t; end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin {o[99:54], o[53:0]} = x + 100'd0; end endtask
  reg [99:0] h;
  assign w = &g(a ^ q,b[0]);
  always @(posedge clk) begin y <= {f(a,b[1]), b}; if (b[2]) z <= (f(~a,1'b1) == f(q,b[0])); k(a, b[1], h); q <= h; end
endmodule
