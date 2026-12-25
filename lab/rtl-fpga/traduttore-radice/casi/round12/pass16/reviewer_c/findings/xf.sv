module xf(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; always_ff @(negedge clk) m[a[3:0]] <= d; assign o = m[a[6:4]];
endmodule
