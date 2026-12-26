
module t45(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; generate for (genvar g = 0; g < 16; g++) begin : b always_ff @(posedge clk) if (n[g % 3]) q[g] <= g > 0 ? q[g-1] : c; end endgenerate always_ff @(posedge clk) for (int g = 0; g < 16; g++) if (n[g % 3]) w[g] <= g > 0 ? w[g-1] : c; assign y = q; assign e = w;
endmodule
