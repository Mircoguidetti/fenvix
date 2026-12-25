module q02u(input clk, input rst, input en, input [7:0] d, output logic [15:0] n);
 always_ff @(posedge clk) if (rst) n <= 0; else if (en) n <= n + 16'(d);
endmodule
module q02(input clk, input rst, input en, input [7:0] a, output logic [15:0] y);
 wire [15:0] sum, ref_sum;
 q02u u0(.clk(clk), .rst(rst), .en(en), .d(a), .n(sum));
 q02u u1(.clk(clk), .rst(rst), .en(en), .d(a), .n(ref_sum));
 always_ff @(posedge clk) y <= sum / ref_sum;
endmodule
