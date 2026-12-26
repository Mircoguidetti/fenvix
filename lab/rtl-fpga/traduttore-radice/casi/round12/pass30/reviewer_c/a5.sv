module q #(parameter logic [3:0] D = 1)(input clk, input [7:0] d, input [4:0] i, output logic [15:0] n, output logic [7:0] y);
 logic [7:0] m [D + 4'd3]; assign n = $size(m); always_ff @(posedge clk) begin m[0] <= d; m[1] <= m[0]; y <= m[1]; end
endmodule
module a5(input clk, input [7:0] d, input [4:0] i, output [15:0] n0, n1, output [7:0] y0, y1); q #(15) u(clk, d, i, n0, y0); q v(clk, d, i, n1, y1); endmodule
