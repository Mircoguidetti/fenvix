// 68 bit carry save row: three partial products with a sign, one compressor, sum
module csa68 #(parameter int W=68) (input logic [W-1:0] a,b,c, output logic [W-1:0] s, k); assign s=a^b^c; assign k={(a[W-2:0]&b[W-2:0])|(b[W-2:0]&c[W-2:0])|(a[W-2:0]&c[W-2:0]),1'b0}; endmodule
module l01 (input logic clk, input logic signed [34:0] x, y, z, output logic [67:0] p);
  logic [67:0] s, k; csa68 u(.a(68'(x)), .b(68'(y) << 2), .c(68'(z) << 4), .s(s), .k(k)); always_ff @(posedge clk) p <= s + k;
endmodule
