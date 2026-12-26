module a9(input clk, input [7:0] a, b, output [8:0] s, output [15:0] p, output c, output [7:0] m, output [3:0] gt);
wire [8:0] cy; assign cy[0] = 0; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : fa wire x = a[i] ^ b[i]; assign s[i] = x ^ cy[i]; assign cy[i+1] = a[i] & b[i] | x & cy[i]; end endgenerate assign s[8] = cy[8];
wire [15:0] pp [8]; for (i = 0; i < 8; i++) assign pp[i] = b[i] ? {8'd0, a} << i : 0; assign p = pp[0] + pp[1] + pp[2] + pp[3] + pp[4] + pp[5] + pp[6] + pp[7];
assign c = &{a, b}; assign m = a > b ? a : b; assign gt = {a > b, a >= b, $signed(a) > $signed(b), $signed(a) > b};
endmodule
