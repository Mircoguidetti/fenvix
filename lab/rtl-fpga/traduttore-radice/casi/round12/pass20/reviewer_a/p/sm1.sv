
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_comb begin x = a; x[3:0] = x[7:4]; x[7:4] = x[3:0] ^ b[3:0]; end assign o = x; assign e = {a[7:4] ^ b[3:0], a[7:4]};
endmodule
