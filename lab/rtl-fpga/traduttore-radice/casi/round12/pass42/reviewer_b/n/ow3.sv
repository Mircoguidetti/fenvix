module p1(input logic [2:0] a, output bit [3:0] y); for (genvar i = 0; i < 4; i++) begin always_comb if (a[i] == 0) y[i] = 1; else y[i] = 0; end endmodule
module p2(input logic [2:0] a, output bit [3:0] y); always_comb if (a[3] == 0) y = 1; else y = 0; endmodule
module p3 #(int K = 3)(input logic [2:0] a, output bit [3:0] y); always_comb if (a[K] == 0) y = 1; else y = 0; endmodule
module p4 #(int K = 3)(input logic [2:0] a, output bit [3:0] y); always_comb if (!a[K]) y = 1; else y = 0; endmodule
module p5 #(int K = 3)(input logic [2:0] a, output bit [3:0] y); always_comb if (a[K]) y = 0; else y = 1; endmodule
module p6 #(int K = 8)(input logic [7:0] a, output bit [3:0] y); always_comb if (a[K +: 2] == 0) y = 1; else y = 0; endmodule
module p7(input logic [2:0] a, output bit [3:0] y); for (genvar i = 0; i < 4; i++) begin always_comb if (!a[i]) y[i] = 1; else y[i] = 0; end endmodule
module p8(input logic [31:0] a, output bit [3:0] y); for (genvar i = 0; i < 4; i++) always_comb if (a[(i+1)*8 +: 8] == 0) y[i] = 1; else y[i] = 0; endmodule
