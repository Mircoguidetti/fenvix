module f44(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; begin f[69:49] = x[20:0]; f[48:0] = ~x[48:0]; end endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end else begin t[69:15] = x[54:0]; t[14:0] = ~x[14:0]; end g = ~t; end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; for (i = 0; i < 70; i = i + 1) o[i] = x[i] ^ e; endtask
  reg [69:0] h;
  assign w = g(q,1'b1) >> 1;
  always @(posedge clk) begin y <= (b[0] ? f(a,1'b1) : a); if (b[2]) z <= f(q,b[1]) + 1; k(g(a,1'b1), b[1], h); q <= h >> 1; end
endmodule
