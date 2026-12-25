module t(input clk, input [7:0] a, output logic [2:0] s); always_ff @(posedge clk) unique0 case(a[1:0]) 0: s<=1; 1: s<=2; endcase endmodule
