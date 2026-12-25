module t_u1(input clk, input a, b, output logic o); logic t; always @* begin t <= a; end always @* o = t ^ b; endmodule
