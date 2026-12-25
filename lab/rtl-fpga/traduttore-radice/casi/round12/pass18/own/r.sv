module r1(input bit signed [2:0] p, output g, h); assign g = p inside {[2'sh2:8]}; assign h = p>=2'sh2 && p<=8; endmodule
module r2(input bit signed [3:0] x, output g, h); assign g = x inside {[-4'sd1:-9]}; assign h = 0; endmodule
module r3(input [3:0] y, output logic g, output h); always_comb case (y) inside [4'h0:4'ha], [3'h0:5'sh15]: g = 1; default: g = 0; endcase assign h = 0; endmodule
