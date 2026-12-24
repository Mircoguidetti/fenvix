module dv5(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= {(e / (e + 8'sd0)), ({a, a} / {2{a}})} + (~(~d & ~8'd0)) / d;
endmodule
