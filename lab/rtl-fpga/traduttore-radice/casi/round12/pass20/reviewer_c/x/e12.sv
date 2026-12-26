module c #(parameter V = 5)(input signed [7:0] a, output o); assign o = a / V == 1; endmodule
module t_e12(input clk, input [7:0] a, output o); typedef struct packed {logic [7:0] th; logic en;} s; localparam s C = '{th: 5, en: 1}; c #(.V(C.th)) u(a, o); endmodule
