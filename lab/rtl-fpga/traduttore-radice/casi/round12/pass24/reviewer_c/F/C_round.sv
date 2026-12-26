module top(input signed [15:0] x, input signed [31:0] acc, output [15:0] y, e, output [31:0] q, r);
  assign y = 16'(16'(x >>> 1) + x[0]);            // half, rounded
  wire signed [15:0] h = x >>> 1; assign e = h + {15'd0, x[0]};
  assign q = 32'(32'(acc >>> 8) + acc[7]);        // scale of an accumulator, rounded
  wire signed [31:0] k = acc >>> 8; assign r = k + {31'd0, acc[7]};
endmodule
