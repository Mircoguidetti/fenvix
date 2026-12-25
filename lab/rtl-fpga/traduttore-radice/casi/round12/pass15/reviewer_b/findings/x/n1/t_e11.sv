module t_e11(input clk, input a, output logic [3:0] n); logic p; initial n = 0; always @(a) begin p = 1; p = 0; end always @(posedge p) n = n + 1; endmodule //SIM a=0;a=1;a=0;a=1 -> n
