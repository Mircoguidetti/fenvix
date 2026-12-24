module tristate_half_u(input clk, input a, output reg [3:0] q4); 
  always @(posedge clk) if (a) q4 <= 4'b101z; else q4 <= 5;
endmodule
module tristate_half(input clk, input a, output [3:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  tristate_half_u u0(.clk(half), .a(a), .q4(o));
endmodule
