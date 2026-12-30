module a1(input clk, input [3:0] a, input [15:0][7:0] d, output logic [15:0][7:0] q, output logic [7:0] y); // locals in functions/tasks, arrays by output
 task automatic step(input int i, inout logic [15:0][7:0] v); if (v[i] > v[i+1]) {v[i], v[i+1]} = {v[i+1], v[i]}; endtask
 logic [15:0][7:0] v; always_comb begin v = d; for (int s=0;s<4;s++) for (int i=0;i<15;i++) step(i, v); end always_ff @(posedge clk) q <= v; assign y = v[a]; endmodule
