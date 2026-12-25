module sh1(input [31:0] x, output [31:0] y); assign y = x >> 1; endmodule
module int_port_shr(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] h);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  sh1 u(.x({16'b0, m[0]} - {16'b0, m[1]}), .y(h));
endmodule
