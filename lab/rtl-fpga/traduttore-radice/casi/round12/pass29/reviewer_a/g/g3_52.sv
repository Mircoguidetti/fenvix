// assign o[g*4 +: 4] = 4'(($clog2(4'($clog2(K)))) + a[3:0]);
module g3_52(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h58; localparam int W = 7; localparam [7:0] Q = 8'h8a;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = (10 + 8'sd63);
  assign o[g*4 +: 4] = 4'(($clog2(4'($clog2(K)))) + a[3:0]);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
