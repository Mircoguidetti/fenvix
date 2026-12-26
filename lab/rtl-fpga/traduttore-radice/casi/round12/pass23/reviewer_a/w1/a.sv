//# a
module t(input clk, input [7:0] a, output logic [15:0] o, p); task tk; input [7:0] x; begin: b integer i; for (i=0;i<8;i=i+1) o[i] <= x[7-i]; end endtask always @(posedge clk) begin tk(a); if (a[0]) disable_me; end task disable_me; p <= p + 1; endtask initial p = 0; endmodule
