module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] k = 3; initial o = k; initial k = 7; always_ff @(posedge clk) o <= o + d; endmodule
