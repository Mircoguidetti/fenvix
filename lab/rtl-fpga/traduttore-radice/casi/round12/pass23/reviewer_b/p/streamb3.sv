module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4]; logic [31:0] q; always_comb begin {>>{m}}=w; q={<<8{m}}; end assign y={m[0],m[3],q[7:0]}; assign r={w[31:24],w[7:0],w[31:24]};

endmodule
