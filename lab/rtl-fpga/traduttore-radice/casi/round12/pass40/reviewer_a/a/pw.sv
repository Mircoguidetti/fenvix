module p1(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z, output logic b); assign z = 16'((x >>> 2) ** 2); assign b = ((x >>> 2) ** y[0]) == y; endmodule
module p2(input logic signed [7:0] x, input logic [7:0] y, output logic signed [15:0] z); assign z = (x >>> 2) ** 2; endmodule
module p3(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = ((x / 4) ** 2) + y; endmodule
module p4(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = {8'd0, y} + ((x >>> 1) ** 2'd3); endmodule
module p5(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + ((y >>> 1) ** 2); endmodule
module p6(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + ((x[7:0] >>> 1) ** 2); endmodule
module p7(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + 16'((x <<< 1) ** 2); endmodule
module p8(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + ((x >> 1) ** 2); endmodule
module p9(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y * ((y[0] ? x >>> 1 : 8'sd3) ** 2); endmodule
