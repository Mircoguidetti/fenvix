module r5a(input clk, input [2:0] j, input [3:0] d, input [1:0] we, output [39:0] o);
logic [1:0][4:0][3:0] t; for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) if (we[g] && j < 5) t[g][j] <= d; assign o = t;
endmodule
module r5b(input clk, input [3:0] j, input [3:0] d, input [1:0] we, output [39:0] o);
logic [1:0][4:0][3:0] t; for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) if (we[g] && j < 5) t[g][j] <= d; assign o = t;
endmodule
module r5c(input clk, input [7:0] j, input [3:0] d, input [1:0] we, output [39:0] o);
logic [1:0][4:0][3:0] t; for (genvar g = 0; g < 2; g++) always_latch if (!clk && we[g] && j < 5) t[g][j] = d; assign o = t;
endmodule
module r5d(input clk, input [2:0] j, input [3:0] d, input [1:0] we, output [39:0] o);
logic [1:0][4:0][3:0] t; for (genvar g = 0; g < 2; g++) always_latch if (!clk && we[g] && j < 5) t[g][j] = d; assign o = t;
endmodule
