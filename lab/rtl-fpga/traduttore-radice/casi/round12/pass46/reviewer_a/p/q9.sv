module q9(input clk, en, input [63:0] a, b, output logic [7:0] q, output logic [63:0] r);
 logic c; assign c = en & ~en; always_ff @(posedge clk) r <= a;
 wire [63:0] w = {(r & ~r), 32'd3};
 always @(w or posedge c) q = 8'd5;
endmodule
