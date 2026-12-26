module o2(input clk, input [7:0] a [2], b, output logic [7:0] q, r, s);
logic [7:0] x [2], y [2]; always_ff @(posedge clk) begin x <= b[0] ? a : y; y <= x; end assign q = x == y; assign r = x[0]; assign s = {x[1][3:0], y[0][7:4]};
endmodule
