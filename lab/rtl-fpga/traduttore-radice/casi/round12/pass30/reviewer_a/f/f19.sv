module f19(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; begin f[4:4] = x[0:0]; f[3:0] = ~x[3:0]; end endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end endcase g = t + x; end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) o[i] = ^(x >> i); 2'd1: for (i = 0; i < 5; i = i + 1) o[i] = x[4-i]; default: begin o[4:1] = x[3:0]; o[0:0] = ~x[0:0]; end endcase endtask
  reg [4:0] h;
  assign w = g(q,1'b1) % 7;
  always @(posedge clk) begin y <= {4'd0, g(q,1'b1)}; z <= -g(~a,b[0]); k(q, b[1], h); q <= h; end
endmodule
