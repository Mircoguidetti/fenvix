`default_nettype none
module q(input wire clk, input wire we, input wire [3:0] a, output reg [3:0] o);
  always @(posedge clk) if (we) o <= a;
endmodule
`default_nettype wire
module zz(input a, output b); assign c = a; assign b = c; endmodule
