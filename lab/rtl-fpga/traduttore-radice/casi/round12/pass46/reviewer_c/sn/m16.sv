module m16(input clk, en, input [2:0] sel, input [7:0] d, output logic [7:0][7:0] q, output logic [7:0] w); // demux, wired or of buses
logic [7:0] dec; assign dec = 8'(en) << sel; always_ff @(posedge clk) foreach (q[i]) if (dec[i]) q[i] <= d; assign w = {8{dec[0]}} & q[0] | {8{dec[1]}} & q[1] | {8{dec[7]}} & q[7]; endmodule
