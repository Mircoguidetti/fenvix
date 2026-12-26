module f28(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; if (e) begin f[10:4] = x[6:0]; f[3:0] = ~x[3:0]; end else begin f[10:8] = x[2:0]; f[7:0] = ~x[7:0]; end endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin begin t[10:4] = x[6:0]; t[3:0] = ~x[3:0]; end if (e) begin t[10:7] = x[3:0]; t[6:0] = ~x[6:0]; end end g = t ^ (t >> 1); end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin o[10:4] = x[6:0]; o[3:0] = ~x[3:0]; end else for (i = 0; i < 11; i = i + 1) o[i] = x[10-i]; endtask
  reg [10:0] h;
  assign w = f(a,b[1]) / 3;
  always @(posedge clk) begin y <= f(~a,b[0]) % 7; z <= (f(a ^ q,b[0]) > 11'd9); k(a, b[1], h); q <= h; end
endmodule
