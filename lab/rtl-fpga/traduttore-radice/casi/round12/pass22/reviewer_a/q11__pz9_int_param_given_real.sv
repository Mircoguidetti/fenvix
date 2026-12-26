// pz9 int param given real
module sub #(parameter int N = 1)(input [7:0] a, output [15:0] o); assign o = a + N; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(2.5) u(a, g); assign h = a + 3; endmodule
