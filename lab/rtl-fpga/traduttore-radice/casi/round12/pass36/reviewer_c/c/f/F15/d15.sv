module t(input logic [7:0] a [0:1], input logic [7:0] b, output logic [7:0] y [0:1]); assign y = '{a[1] + b, a[0]}; endmodule
