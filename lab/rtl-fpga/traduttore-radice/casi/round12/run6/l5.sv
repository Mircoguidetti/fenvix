module s5(input clk, input a, input [3:0] f8, c, output reg [3:0] l6); // verilator no_inline_module
  reg [3:0] l1; always @* if (clk) l1 = f8 ^ c;  always @* if (a & l1[3]) l6 = l1; 
endmodule
module l5(input clk, input a, input [3:0] b, c, output [3:0] o);
  reg [3:0] f8; always @(posedge clk) f8 <= b; s5 u(clk, a, f8, c, o);
endmodule
