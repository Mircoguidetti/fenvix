module x7(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [4]; wire [7:0] w; assign w = m[0]; always_ff @(posedge clk) begin m[0] <= d; m[1] <= w; end assign o = m[1];
endmodule
