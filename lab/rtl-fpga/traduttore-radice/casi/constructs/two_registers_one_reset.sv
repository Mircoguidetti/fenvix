module two_registers_one_reset(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t, u; always @(posedge clk or posedge rst) if (rst) t <= 0; else begin t <= d; u <= t; end always @(posedge clk) q <= t + u;
endmodule

