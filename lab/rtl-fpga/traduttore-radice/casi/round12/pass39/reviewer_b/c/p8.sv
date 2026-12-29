module t(input logic clk, input logic [7:0] x, input logic sel, output logic [7:0] y);
 logic [7:0] w [0:3]; logic [1:0] k; assign w[3]=x;
 always_ff @(posedge clk) k <= k+1;
 always_ff @(posedge clk) if (k!=3) w[k] <= x ^ w[k+1];
 assign y=w[k]; endmodule