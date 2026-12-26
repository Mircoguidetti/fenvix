module f160(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[10:3], f[2:0]} = x + 11'd5; end 2'd1: begin {f[10:9], f[8:0]} = x + 11'd3; end default: f = 0; endcase endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin for (i = 0; i < 11; i = i + 1) t[i] = x[10-i]; if (e) begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t ^ (t >> 1); end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; begin {o[10:7], o[6:0]} = x + 11'd8; end endtask
  reg [10:0] h;
  assign w = (g(q,b[1]) == g(a ^ q,1'b1));
  always @(posedge clk) begin y <= (f(q,1'b1) == f(~a,b[0])); z <= g(a ^ q,b[1]) / 3; k(g(~a,1'b1), b[1], h); q <= h; end
endmodule
