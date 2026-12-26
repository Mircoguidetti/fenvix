module f112(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[99:54], f[53:0]} = x + 100'd2; end 2'd1: begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: f = 0; endcase endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin {t[99:77], t[76:0]} = x + 100'd3; end g = t << 1; end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin begin {o[99:34], o[33:0]} = x + 100'd5; end if (e) begin o[99:30] = x[69:0]; o[29:0] = ~x[29:0]; end end endtask
  reg [99:0] h;
  assign w = f(q,1'b1) * 3;
  always @(posedge clk) begin y <= (f(~a,b[1]) > 100'd9); if (b[2]) z <= {4'd0, f(a ^ q,1'b1)}; k(f(a ^ q,b[0]), b[1], h); q <= h >> 1; end
endmodule
