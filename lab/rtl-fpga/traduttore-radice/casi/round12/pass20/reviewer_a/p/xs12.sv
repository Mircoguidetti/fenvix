
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) y <= {y[6:0], ^(y & 8'hb8)} + (c ? a : '0); logic [7:0] z; always_ff @(posedge clk) z <= {z[6:0], z[7] ^ z[5] ^ z[4] ^ z[3]} + (c ? a : 8'd0); assign o = y; assign e = z;
endmodule
