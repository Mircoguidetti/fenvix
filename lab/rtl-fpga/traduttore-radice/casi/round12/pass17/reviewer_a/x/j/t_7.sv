module t_7(input clk, input [3:0] a, output logic [1:0] o); localparam logic [3:0] T = 4'b1x00; always_comb casez (a) T: o = 1; 4'b0100: o = 2; default: o = 3; endcase endmodule
