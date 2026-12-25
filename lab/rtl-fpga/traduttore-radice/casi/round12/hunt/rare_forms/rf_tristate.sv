module rf_tristate(input clk, input a, b, e, output q, r);
  wire w; bufif1 g0(w, a, e); bufif0 g1(w, b, e); assign q = w; tri1 t; assign t = e ? a : 1'bz; assign r = t;
endmodule
