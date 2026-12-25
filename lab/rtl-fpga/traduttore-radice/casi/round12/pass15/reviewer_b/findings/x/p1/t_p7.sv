module t_p7(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin int k = 0; k = k + d; q <= k; end endmodule //SIM clk=0,d=3;clk=1;clk=0;clk=1 -> q
