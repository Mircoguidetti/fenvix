module csa #(parameter int N = 64)(input clk, input [1:0] op, input [15:0] d, output logic [15:0] y);
 localparam logic [1:0] OP_ANY = 2'b1?;
 localparam int N0 = N;
 localparam int N1 = (N0 / 3) * 2 + N0 % 3;
 localparam int N2 = (N1 / 3) * 2 + N1 % 3;
 localparam int N3 = (N2 / 3) * 2 + N2 % 3;
 localparam int N4 = (N3 / 3) * 2 + N3 % 3;
 localparam int N5 = (N4 / 3) * 2 + N4 % 3;
 localparam int N6 = (N5 / 3) * 2 + N5 % 3;
 localparam int N7 = (N6 / 3) * 2 + N6 % 3;
 localparam int N8 = (N7 / 3) * 2 + N7 % 3;
 localparam int N9 = (N8 / 3) * 2 + N8 % 3;
 localparam int N10 = (N9 / 3) * 2 + N9 % 3;
 if (N10 > 2) begin : g always_ff @(posedge clk) casez (op) OP_ANY: y <= d; default: y <= ~d; endcase end
 else begin : h always_ff @(posedge clk) y <= d + N10; end
endmodule
module t(input clk, input [1:0] op, input [15:0] d, output [511:0] y); for (genvar g = 0; g < 32; g++) csa #(g + 9) u(clk, op, d, y[16*g +: 16]); endmodule
