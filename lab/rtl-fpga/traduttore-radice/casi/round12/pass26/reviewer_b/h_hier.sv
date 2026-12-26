//C clk=2
module core(input clk, input [7:0] d, output [7:0] q); reg [7:0] acc = 0; reg [3:0] st; always @(posedge clk) begin acc <= acc + d; st <= acc[3:0]; end assign q = acc; 
  function [7:0] peek; input [1:0] k; peek = acc >> k; endfunction endmodule
module mon(input clk, input [3:0] x, output reg [3:0] c); always @(posedge clk) if (x[0]) c <= c + 1; endmodule
module hier(input clk, input [7:0] d, input [1:0] k, output [7:0] q, output [3:0] z, output [7:0] p, output [3:0] c);
  core u(clk, d, q); assign z = u.st ^ u.acc[7:4]; assign p = u.peek(k); wire [3:0] cc; assign c = u.m.c;
endmodule
bind core mon m(.clk(clk), .x(st), .c());
