module t_zb(input clk, input a, output o); function isz(input x); isz = x === 1'bz; endfunction assign o = isz(a); endmodule
