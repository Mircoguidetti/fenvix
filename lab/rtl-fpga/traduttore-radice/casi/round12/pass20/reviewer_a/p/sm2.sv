
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; assign x[0] = a[0]; for (genvar i = 1; i < 8; i++) assign x[i] = x[i-1] ^ a[i]; assign o = x; assign e = {^a, ^a[6:0], ^a[5:0], ^a[4:0], ^a[3:0], ^a[2:0], ^a[1:0], a[0]};
endmodule
