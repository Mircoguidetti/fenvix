module real_untyped_port(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [11:0] w; real_untyped_port_c #(.K(3.5)) u(w); always @(posedge clk) q <= w + d;
endmodule
module real_untyped_port_c #(parameter K = 2)(output [11:0] y); assign y = K * 2; endmodule
