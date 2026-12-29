module m4(input clk, input v, input [3:0] c, output logic signed [7:0] y);
logic [3:0] A; logic signed [3:0] w; logic signed [7:0] h; assign h = 8'(v); assign A = 4'({4{v}}); assign w = c;
always_ff @(posedge clk) if (v) y <= h + $signed({1'b0,A}) * w;
endmodule
