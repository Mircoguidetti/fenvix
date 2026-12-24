module start_index(input clk, input [1:0] a, input [7:0] d, output reg [7:0] y, output [7:0] z, output reg [7:0] v); integer i; reg [7:0] m [4], n [4]; localparam logic [7:0] T [4] = '{9, 8, 7, 6};
  integer p; function [7:0] at(input integer k); at = T[k]; endfunction
  initial begin m[1] = 5; n[0] = m[p]; m[0] = 7; v = T[p + 1]; y = at(p); n[1] = n[p] + 1; end
  always @(posedge clk) begin y <= n[a]; m[a] <= d; v <= v + 1; end assign z = m[a];
endmodule
