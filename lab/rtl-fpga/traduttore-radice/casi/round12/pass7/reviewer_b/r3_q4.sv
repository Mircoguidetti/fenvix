//C clk=2
module q4(input clk, input [7:0] a, b, output logic [39:0] y0); logic [15:0] m [4]; always_ff @(posedge clk) m[a[1:0]] <= {a, b}; assign y0 = 40'(32'(m[b[1:0]]) - 32'(m[b[3:2]])); endmodule
