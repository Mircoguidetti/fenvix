module t_k2(input clk, input [7:0] a, output logic [15:0] y); always_ff @(posedge clk) y <= {<<4{a}}; endmodule //S clk=0,a=33;clk=1 //O y //W 0 1200
