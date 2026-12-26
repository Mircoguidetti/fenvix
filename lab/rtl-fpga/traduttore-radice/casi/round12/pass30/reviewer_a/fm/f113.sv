module f113(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) f[i] = x[i] ^ e; 2'd1: begin f[0] = ^x; for (i = 1; i < 5; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: f = 0; endcase endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin for (i = 0; i < 5; i = i + 1) t[i] = x[4-i]; g = ~t; end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: begin {o[4:3], o[2:0]} = x + 5'd4; end 2'd1: begin {o[4:3], o[2:0]} = x + 5'd6; end default: o = ~x; endcase endtask
  reg [4:0] h;
  assign w = -g(q,b[1]);
  always @(posedge clk) begin y <= g(~a,b[1]); z <= g(~a,b[0]) * 3; k(q, b[1], h); q <= h >> 1; end
endmodule
