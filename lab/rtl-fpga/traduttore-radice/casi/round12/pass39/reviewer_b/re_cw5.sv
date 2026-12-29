module cw5(input clk, input rst_n, input [3:0] a, output logic [7:0] n, output busy);
 // counter of the end of a job: the state is 1 after the start
 logic [1:0] st = 2'd1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= 1; else st <= a[1:0];
 logic [1:0] fnx_m [0:1]; always @(posedge clk) fnx_m[0] <= fnx_m[1] + 1; assign fnx_m[1] = st ^ 2'd3; assign busy = |fnx_m[1]; wire idle = ~busy; always_ff @(negedge idle) n <= n + 1;
endmodule
