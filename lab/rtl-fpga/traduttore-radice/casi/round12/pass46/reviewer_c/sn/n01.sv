module n01(input clk, input logic [31:0] ai, bi, input s, output logic signed [32:0] t, output logic signed [32:0] t2, output logic c, output logic signed [32:0] w); typedef logic signed [15:0] e_t; typedef e_t [1:0] v_t; v_t a, b; assign a = ai, b = bi; 
always_ff @(posedge clk) begin t <= a[s] + b[s]; c <= a[0] < b[0]; t2 <= a[s] * b[s]; w <= a[0]; end endmodule
