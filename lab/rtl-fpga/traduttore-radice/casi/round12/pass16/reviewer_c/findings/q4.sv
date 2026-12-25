module q4(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire [63:0] n = {32'h80000000, 32'hffffffff}; assign o = $signed(n[63:32]) / $signed(n[31:0]);
endmodule
