module t_w4(input a, e, output y, z); tri1 w; dr u(w, e); dr v(w, a); assign y = w; tri0 x; assign x = e ? a : 1'bz; assign z = x; endmodule
module dr(inout p, input g); assign p = g ? 1'b0 : 1'bz; endmodule
