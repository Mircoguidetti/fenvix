module pa #(parameter int N = 2, parameter int V [N] = '{default: 0})(input [7:0] a, output logic [7:0] y); always_comb begin y = a; for (int i = 0; i < N; i++) y = y * 8'(V[i]) + 8'(i); end endmodule
module g_param_array(input clk, input [7:0] a, output [7:0] y, z); pa #(3, '{3, 5, 7}) u(a, y); localparam int Q [4] = '{1, 2, 3, -4}; pa #(.N(4), .V(Q)) v(a, z); endmodule
