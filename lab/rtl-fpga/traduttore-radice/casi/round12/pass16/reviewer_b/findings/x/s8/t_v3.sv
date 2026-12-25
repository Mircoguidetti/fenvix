module t_v3(input clk, input [3:0] a, output logic [7:0] q); always @(posedge clk) begin q = 0; repeat (a) q = q + 3; end endmodule //S clk=0,a=5;clk=1 //O q //W 0 f
