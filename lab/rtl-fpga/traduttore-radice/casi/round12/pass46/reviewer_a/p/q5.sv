module q5(input clk, en, input [31:0] a, b, output logic [7:0] q, output logic [31:0] r);
 logic c; assign c = en & ~en; always_ff @(posedge clk) r <= a;
 wire [31:0] w = {31'b0, (a & ~a) != 0};
 always @(w or posedge c) q = 8'd5;
endmodule
