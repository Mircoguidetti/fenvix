// a12 casez loop in priority function inside parameter port default
module c #(parameter [3:0] M = 4, parameter int N = f(M))(input [7:0] a, output [15:0] g); function automatic int f(input [3:0] m); casez (m) 4'b1???: f = 1; 4'b01??: f = 2; default: f = 5; endcase endfunction assign g = a + N; endmodule
module t(input [7:0] a, output logic [15:0] g, h); c u(a, g); assign h = a + 2; endmodule
