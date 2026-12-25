module t_s14(input clk, input a, output reg [3:0] q); //CLK clk=2
wire x; reg r; assign x = r; always @(posedge clk) r <= a; always @(posedge clk) begin q[0] <= x; q[1] = x; q[2] <= $isunknown(r); q[3] <= r !== 1'bx; end endmodule
