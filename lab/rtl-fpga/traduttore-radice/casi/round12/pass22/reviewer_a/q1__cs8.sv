// cs8
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 typedef logic signed [3:0] n_t;
 assign g = n_t'(a);
 assign h = {{12{a[3]}}, a[3:0]};
endmodule
