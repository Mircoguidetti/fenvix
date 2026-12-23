module t(input clk, input [3:0] x, output [3:0] z); reg [3:0] m = 4'd9; reg [3:0] n = 4'd12; always @(posedge clk) {m[1:0], n[3:1]} <= {x, x[0]}; assign z = m ^ {n[2:0],n[3]}; endmodule
