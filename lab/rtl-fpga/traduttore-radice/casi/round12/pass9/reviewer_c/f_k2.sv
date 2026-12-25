module k2(input clk, we, input [2:0] wa, i, j, input [7:0] d, input [4:0] s, input [7:0] a, b, output logic [31:0] y);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[wa] <= d;
 wire [31:0] t = {32{a < b}}; assign y = 32'(t > 32'(m[i]));
endmodule
