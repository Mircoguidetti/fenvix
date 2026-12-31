
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [4], n [4], o [4]; always_ff @(posedge clk) if (en) begin m[i[1:0]] <= a[7:0]; n[j[1:0]] <= b[7:0]; end assign o = rst ? m : n; assign y = {o[0], o[1], o[2], o[3]};
endmodule
