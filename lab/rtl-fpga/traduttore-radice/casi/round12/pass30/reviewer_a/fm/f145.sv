module f145(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; begin {f[69:4], f[3:0]} = x + 70'd5; end endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t; end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; case (x[1:0]) 2'd0: begin {o[69:6], o[5:0]} = x + 70'd4; end 2'd1: begin o[0] = ^x; for (i = 1; i < 70; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = 0; endcase endtask
  reg [69:0] h;
  assign w = f(a ^ q,b[0]) / 3;
  always @(posedge clk) begin y <= ^g(q,1'b1); if (b[2]) z <= $signed(g(~a,b[1])); k(q, b[1], h); q <= h; end
endmodule
