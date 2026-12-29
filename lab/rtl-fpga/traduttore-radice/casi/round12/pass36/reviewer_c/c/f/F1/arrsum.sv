module t(input logic [7:0] a [4], output logic [9:0] y, output logic [7:0] o); assign y = a.sum() with (10'(item)); assign o = a.or(); endmodule
