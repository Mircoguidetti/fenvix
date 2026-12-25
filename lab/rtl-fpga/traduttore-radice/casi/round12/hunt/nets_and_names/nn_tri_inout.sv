module tp1(input e, d, inout p, output i); assign p = e ? d : 1'bz; assign i = p; endmodule
module nn_tri_inout(input clk, input e, a, b, output q, r); wire w; tp1 u(e, a, w, q), v(~e, b, w, r); endmodule
