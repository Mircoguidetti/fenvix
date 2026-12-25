module start(input clk, input [3:0] a, output logic [31:0] y, output [3:0] w);
 logic [3:0] r = 2; always @(posedge clk) r <= r + 2; assign w = r + 4'd3; wire c0 = w == 0; always_ff @(negedge c0) y <= y + 1;
endmodule
module other(input clk, input [7:0] m, n, input [4:0] s, output logic [31:0] y2);
 always_ff @(posedge clk) y2 <= (~32'(m != n)) >> s;
endmodule
module nb3(input clk, input [7:0] m, n, input [4:0] s, output [31:0] p, q, output [3:0] w);
 start u(clk, m[3:0], p, w); other v(clk, m, n, s, q);
endmodule
