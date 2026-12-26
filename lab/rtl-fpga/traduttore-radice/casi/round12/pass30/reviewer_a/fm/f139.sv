module f139(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) f[i] = ^(x >> i); 2'd1: begin f[0] = ^x; for (i = 1; i < 5; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: f = x + 1; endcase endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end else t = ~x; g = t + x; end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; begin o[4:3] = x[1:0]; o[2:0] = ~x[2:0]; end endtask
  reg [4:0] h;
  assign w = g(a,b[0]) + 1;
  always @(posedge clk) begin y <= ^f(a,1'b1); z <= g(a ^ q,1'b1) / 3; k(a, b[1], h); q <= h; end
endmodule
