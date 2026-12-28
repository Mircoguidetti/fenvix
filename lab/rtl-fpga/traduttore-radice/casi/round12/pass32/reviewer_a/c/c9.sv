// c9 generate drives some
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:3] = '{default: 8'd1}; for (genvar g = 0; g < 2; g++) s u(m[g]); initial begin r = m[1]; end always @(posedge clk) r <= r ^ y; assign y = m[2]; endmodule
