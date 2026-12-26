module v10(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [1:0] v; always @(posedge v[0]) q <= q + a; assign v = {en, clk};
always @(posedge v) r <= r + 1;
endmodule
