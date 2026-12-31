
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef struct packed {logic [3:0] x, y;} c_t; c_t [1:0][3:0] m; always_ff @(posedge clk) begin m[en][i[1:0]].x <= a[3:0]; m[~en][j[1:0]].y <= b[3:0]; end assign y = {m[1][2], m[0][1]};
endmodule
