module a05 (input logic clk, input logic [3:0][3:0][7:0] a, input logic [1:0] r, c, input logic [7:0] d, input logic w, sw, output logic [3:0][3:0][7:0] m, output logic [15:0] tr); // matrix with row swap, element write, trace
always_ff @(posedge clk) begin if (sw) {m[r], m[c]} <= {m[c], m[r]}; else if (w) m[r][c] <= d; else m <= a; tr <= 16'(m[0][0]) + m[1][1] + m[2][2] + m[3][3]; end endmodule
