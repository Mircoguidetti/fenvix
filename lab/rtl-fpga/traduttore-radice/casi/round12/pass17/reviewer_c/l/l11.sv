module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); function logic [3:0] f(input [3:0] a); f[a[1:0]] = 1; endfunction assign y = f(d); assign z = 0; endmodule
