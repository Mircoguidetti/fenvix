module red_xor_one(input clk, input a, b, output q, r);
  wire [31:0] w = {31'b0, a ^ b};
  wire [63:0] v = {63'b0, a & b};
  assign q = ^w; assign r = ^v;
endmodule
