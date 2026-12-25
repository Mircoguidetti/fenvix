module t(input clk, input [3:0] q, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[1:8]; int i; always_comb i=q*3; always_ff @(posedge clk) m[i] <= d; assign o=m[p+4'd1]; endmodule
