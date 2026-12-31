//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [3:0][7:0] m [8]; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) if (a[i]) m[s][i] <= b; assign z = m[t]; assign y = 0;
endmodule
