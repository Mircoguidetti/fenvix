module q10(input clk, en, input [31:0] a, b, output logic [7:0] q, output logic [31:0] r);
 logic c; assign c = en & ~en; always_ff @(posedge clk) r <= a;
 wire [31:0] w = en ? (a ^ a) : (b ^ b);
 always @(w or posedge c) q = 8'd5;
endmodule
