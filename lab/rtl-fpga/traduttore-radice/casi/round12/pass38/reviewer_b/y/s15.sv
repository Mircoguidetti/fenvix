
module s15(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [63:0] ac; always_ff @(posedge clk) if (rst) ac <= 0; else ac <= ac + 32'(x) * y; assign q = ac[63:56]; assign r = ac[15:0];
endmodule
