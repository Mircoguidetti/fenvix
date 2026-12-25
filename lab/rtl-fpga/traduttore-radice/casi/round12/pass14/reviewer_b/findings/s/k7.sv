module t_k7(input a, e, f, output tri1 y); od u1(y, e); od u2(y, f); endmodule
module od(output y, input e); assign y = e ? 1'b0 : 1'bz; endmodule
