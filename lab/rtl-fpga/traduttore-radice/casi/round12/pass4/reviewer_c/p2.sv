// the read is in the loop bound/condition, or in the called task
module p2(input clk, input [2:0] n, input [7:0] d, output reg [7:0] c, e, output reg [7:0] f [0:1]);
  integer i;
  always @(posedge clk) begin : w integer j; for (j=0; j < 8 && c[j]; j=j+1) c <= c ^ (d >> j); if (n==0) c <= d; end
  task automatic tk(input [7:0] z); e <= e + z; endtask
  always @(posedge clk) begin : v integer j; for (j=0;j<n;j=j+1) tk(d); end
  always @(posedge clk) begin : u integer j; for (j=0;j<n;j=j+1) f[1] <= f[1] + d; f[0] <= f[1]; end
endmodule
