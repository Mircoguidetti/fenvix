module t_genfn(input clk, input [15:0] a, output logic [15:0] o); function automatic [15:0] rot(input [15:0] x, input int n); return (x << n) | (x >> (16-n)); endfunction
 localparam logic [15:0] K = rot(16'h1234, 5); always_ff @(posedge clk) o <= rot(a, 3) ^ rot(a ^ K, int'(a[3:0])); endmodule
