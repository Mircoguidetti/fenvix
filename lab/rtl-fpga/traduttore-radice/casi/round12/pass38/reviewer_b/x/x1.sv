
module x1(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
typedef union packed { logic [31:0] w; logic [3:0][7:0] b; struct packed { logic [15:0] h, l; } s; } u; u x; always_ff @(posedge clk) begin x.b[i] <= a; if (e) x.s.h <= {a, b}; end assign q = x.b[j]; assign r = x.w;
endmodule
