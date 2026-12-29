module t(input logic clk, input logic [-1:-8] a, input logic [2:9] b, input logic signed [3:0] i, input logic [2:0] j, output logic x, output logic [3:0] y, output logic [2:0] z, output logic [0:3][1:4] q);
 always_ff @(posedge clk) begin x <= a[int'(i) - 0 < -8 || i >= 0 ? -1 : i]; y <= b[2+j[1:0] +: 4]; z <= a[-1 -: 3]; q[j[1:0]] <= b[6:9]; q[j[2:1]][2:3] <= a[-3:-4]; end
endmodule
