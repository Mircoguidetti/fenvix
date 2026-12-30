module t11(input clk, input [2:0][7:0] a, output logic [2:0][15:0] y); // array of instances with vector split and signed port types
 mm u[2:0](.a(a), .y(y), .clk); endmodule module mm(input clk, input signed [7:0] a, output logic signed [15:0] y); always_ff @(posedge clk) y <= a * a - 16'sd5; endmodule
