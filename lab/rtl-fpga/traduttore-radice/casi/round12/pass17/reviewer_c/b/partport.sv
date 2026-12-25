module s(input [3:0] a, output [3:0] y); assign y = ~a; endmodule
module t(input [3:0] a, output [3:0] y); s u(.a({a[1:0], 1'b1}), .y(y[2:0])); assign y[3] = 0; endmodule
