module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 sub u(.x('{d, e, 8'd3}), .y(q), .z(r)); endmodule module sub(input [7:0] x[3], output [7:0] y, z); assign y = x[0] + x[2], z = x[1];
endmodule
