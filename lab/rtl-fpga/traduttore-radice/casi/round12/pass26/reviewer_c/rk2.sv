module rk2(input clk, input [3:0] v, u, input s, output logic o1); wire z = 0;  assign o1 = 8'hx1 == (s ? u : v); endmodule
