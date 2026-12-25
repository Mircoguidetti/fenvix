module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [31:0] x; always_ff @(posedge clk) x <= {<<8{x ^ {a,d,a,d}}}; assign o = x[p*4 +: 8]; endmodule
