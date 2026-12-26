module f51(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; if (e) begin f[23:8] = x[15:0]; f[7:0] = ~x[7:0]; end else begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t + x; end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; begin for (i = 0; i < 24; i = i + 1) o[i] = x[23-i]; if (e) begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [23:0] h;
  assign w = g(~a,b[1]) >> 1;
  always @(posedge clk) begin y <= g(a,b[0]) % 7; if (b[2]) z <= {4'd0, f(a ^ q,b[0])}; k(g(a,b[1]), b[1], h); q <= h + 1; end
endmodule
