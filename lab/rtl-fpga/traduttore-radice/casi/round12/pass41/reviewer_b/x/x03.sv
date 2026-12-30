module x03(input logic clk, input logic [7:0] a [4], output logic [9:0] y, output logic z); assign y = a.sum() with (10'(item)); assign z = a[0] == a[1];
endmodule
