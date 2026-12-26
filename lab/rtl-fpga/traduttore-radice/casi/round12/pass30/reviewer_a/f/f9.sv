module f9(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end 2'd1: begin f[99:87] = x[12:0]; f[86:0] = ~x[86:0]; end default: for (i = 0; i < 100; i = i + 1) f[i] = x[i] ^ e; endcase endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin for (i = 0; i < 100; i = i + 1) t[i] = x[i] ^ e; if (e) for (i = 0; i < 100; i = i + 1) t[i] = ^(x >> i); end g = t ^ (t >> 1); end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin begin {o[99:21], o[20:0]} = x + 100'd2; end if (e) begin o[99:7] = x[92:0]; o[6:0] = ~x[6:0]; end end endtask
  reg [99:0] h;
  assign w = $signed(f(~a,1'b1));
  always @(posedge clk) begin y <= g(a,b[1]); if (b[2]) z <= f(q,b[1]); k(q, b[1], h); q <= h + 1; end
endmodule
