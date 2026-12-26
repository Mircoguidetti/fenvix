interface bus(input clk); logic [7:0] a, b, y; function logic [7:0] g(); return a ^ b; endfunction always @* y = g(); endinterface
module top(input clk, input [7:0] d, output [7:0] q);
  bus u(clk); assign u.a = d; assign u.b = ~d; assign q = u.y;
endmodule
