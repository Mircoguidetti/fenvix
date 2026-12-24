// two registers, life-post through a function kept as a function / via wire in other module / after the loop
module p1(input clk, input [2:0] n, input [7:0] d, output reg [7:0] c, e, f, output reg [7:0] g);
  integer i; reg [7:0] s;
  function automatic [7:0] h(input [7:0] x); h = c ^ x; endfunction
  always @(posedge clk) begin for (i=0;i<n;i=i+1) begin c <= h(d) + 1; end end
  always @(posedge clk) begin : q integer j; for (j=0;j<n;j=j+1) if (e[j]) e <= {e[6:0], d[j]}; else e[j] <= d[j]; end
  always @(posedge clk) begin : w integer j; j = 0; while (j < n) begin f <= f + d; j = j + 1; end end
  always @(posedge clk) begin : v integer j; for (j=0;j<n;j=j+1) begin s <= d + j; g <= s; end end
endmodule
