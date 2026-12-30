module b4(input clk, en, input [3:0] a, b, output logic [7:0] q, output logic [3:0] r);
 logic c; assign c = en & ~en; always_ff @(posedge clk) r <= a;
 wire [3:0] w = a & ~a;
 always @(w or posedge c) q = 8'd5;
endmodule
