module f141(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; begin begin f[4:4] = x[0:0]; f[3:0] = ~x[3:0]; end if (e) for (i = 0; i < 5; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: begin o[4:2] = x[2:0]; o[1:0] = ~x[1:0]; end default: o = x + 1; endcase endtask
  reg [4:0] h;
  assign w = (g(~a,1'b1) > 5'd9);
  always @(posedge clk) begin y <= {4'd0, g(~a,1'b1)}; z <= g(a,b[1]) / 3; k(a, b[1], h); q <= h; end
endmodule
