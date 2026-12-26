module t_pastgv(input clk, input [7:0] a, output logic [7:0] o); for (genvar i=0;i<8;i++) always_ff @(posedge clk) o[i] <= $past(a[i]) ^ $rose(a[7-i]); endmodule
