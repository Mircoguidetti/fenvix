// c4 port of wider
module c(input [15:0] p, output [15:0] o); assign o = p; endmodule module t(input signed [7:0] a, output logic [15:0] g, h); c u(type(a)'(a), g); assign h = {{8{a[7]}}, a}; endmodule
