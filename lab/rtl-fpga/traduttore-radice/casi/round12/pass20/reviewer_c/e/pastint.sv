module t_pastint(input clk, input [7:0] a, output logic [7:0] o); integer i; always_ff @(posedge clk) for (i=0;i<8;i=i+1) o[i] <= $past(a[i]); endmodule
