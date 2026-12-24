module a22_inside_range(input clk, input signed [3:0] a, output reg [2:0] q);
always @(posedge clk) q <= {a inside {[-3:2]}, a inside {4'b1??0, 3}, a inside {[4'd4:4'd9]}};
endmodule
