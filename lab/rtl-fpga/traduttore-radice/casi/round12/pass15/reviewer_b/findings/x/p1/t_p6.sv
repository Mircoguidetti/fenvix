module t_p6(input clk, input [7:0] a, output logic [7:0] x); task automatic two(output logic [7:0] p, q); p = a; q = a + 1; endtask always_comb two(x, x); endmodule //SIM a=1;a=3 -> x
