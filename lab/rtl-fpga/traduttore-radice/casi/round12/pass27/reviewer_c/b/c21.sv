module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 logic [3:0] n; assign n = y + a; always_ff @(posedge clk iff n[3]) y <= n; 
endmodule
