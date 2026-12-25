module t_b(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x; always_comb begin x = a; x[a[2:0]] ^= 1; x[7:4] += 3; x = x << a[1:0]; x[0] = ^x; end assign o = x; endmodule
