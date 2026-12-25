module t_k5(input a, e, output y); pullup(y); assign y = e ? 1'b0 : 1'bz; endmodule
