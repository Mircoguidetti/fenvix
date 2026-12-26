// r7 param struct array
module t(input clk, input [3:0] a, output logic [7:0] g); typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; localparam s_t [3:0] T = 32'h12345678; logic [1:0] k = 2; logic [7:0] r; initial r = {T[k].y, T[k].x}; always_ff @(posedge clk) begin k <= a; r <= r + k; end assign g = r; endmodule
