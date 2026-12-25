module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; task w(input int k); m[k] <= d; endtask always_ff @(posedge clk) w(p+1); assign o=m[p]; endmodule
