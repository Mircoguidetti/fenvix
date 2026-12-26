interface b; logic [7:0] m [8]; endinterface 
module t_if(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); b x(); assign o = x.m[j]; always_ff @(posedge clk) x.m[i+1] <= d; endmodule
