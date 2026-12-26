module t(input signed [7:0] a, output y);
  assign y = type(a)'(a + 1) inside {[1:9], 20};
endmodule
