//C clk=2
module q_patab(input clk, input [2:0] i, input [1:0] j, output reg [7:0] q, output [11:0] r); localparam int T [5] = '{3, -7, 100, 255, 1}; typedef struct packed {logic [3:0] a; logic [7:0] b;} s_t; localparam s_t S [3] = '{'{1, 2}, '{3, 4}, '{5, 6}}; always @(posedge clk) q <= T[i]; assign r = S[j]; endmodule
