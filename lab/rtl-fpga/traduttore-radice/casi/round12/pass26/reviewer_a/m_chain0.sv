module chain0(input clk, input [7:0] d, output [7:0] q); logic [4:0][7:0] p; assign p[0] = d; for (genvar g = 1; g < 5; g++) always_ff @(posedge clk) p[g] <= p[g-1]; assign q = p[4]; endmodule
