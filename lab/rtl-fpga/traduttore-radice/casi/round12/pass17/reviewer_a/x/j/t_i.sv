module t_i(input clk, input [3:0] a, output logic [1:0] o); localparam logic [3:0] T [2] = '{4'b1x00, 4'd2}; always_comb o = a == T[0] ? 1 : 2; endmodule
