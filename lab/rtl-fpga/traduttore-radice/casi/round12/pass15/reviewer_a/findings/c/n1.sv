module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); integer i; logic [7:0] x; always_comb begin for (i=0;i<8;i=i+1) x[i]=d[7-i]; end always_ff @(posedge clk) o<=x; endmodule
