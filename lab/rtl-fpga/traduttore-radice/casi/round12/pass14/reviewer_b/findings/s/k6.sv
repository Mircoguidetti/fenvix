module t_k6(input a, e, f, output y); od u1(y, e); od u2(y, f); pullup(y); endmodule
module od(output y, input e); assign y = e ? 1'b0 : 1'bz; endmodule
