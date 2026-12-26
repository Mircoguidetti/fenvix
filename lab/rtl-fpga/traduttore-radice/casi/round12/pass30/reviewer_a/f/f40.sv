module f40(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; begin f[99:37] = x[62:0]; f[36:0] = ~x[36:0]; end endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin if (e) begin t[99:98] = x[1:0]; t[97:0] = ~x[97:0]; end else begin t[0] = ^x; for (i = 1; i < 100; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = t << 1; end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin for (i = 0; i < 100; i = i + 1) o[i] = x[i] ^ e; if (e) begin o[99:8] = x[91:0]; o[7:0] = ~x[7:0]; end end endtask
  reg [99:0] h;
  assign w = &f(q,b[0]);
  always @(posedge clk) begin y <= &f(q,b[0]); if (b[2]) z <= g(q,b[0]) >> b[1:0]; k(f(a,b[1]), b[1], h); q <= h; end
endmodule
