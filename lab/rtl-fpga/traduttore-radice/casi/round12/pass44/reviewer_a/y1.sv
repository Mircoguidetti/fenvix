module y1(input clk, input [1:0] op, input [7:0] a, output logic [7:0] w); wire [7:0] k0 = 8'h5a; wire [3:0] lim = 4'd3; assign w = op==3 ? 8'bx : {a[3:0], lim} + 8'd1; endmodule
