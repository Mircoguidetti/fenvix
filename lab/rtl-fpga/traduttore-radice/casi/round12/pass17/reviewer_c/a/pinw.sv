module sub(input [7:0] a, output signed [3:0] y); assign y = a[7:4]; endmodule
module t(input signed [3:0] s, output [7:0] o); sub u(.a(s), .y(o)); endmodule
