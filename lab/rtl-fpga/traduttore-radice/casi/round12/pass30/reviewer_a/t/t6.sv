module cellx(input clk, input en, input [7:0] a, input [7:0] b, input [3:0] op, output reg [7:0] q, output reg v);
  always @(posedge clk) if (en) begin q <= op[0] ? a + b : a ^ b; v <= ^a & op[1]; end
endmodule
module t6(input clk, input [1023:0] en, input [8191:0] a, input [8191:0] b, input [4095:0] op, output [8191:0] q, output [1023:0] v);
  genvar i; generate for (i = 0; i < 1024; i = i + 1) begin : G
    cellx u(.clk(clk), .en(en[i]), .a(a[8*i +: 8]), .b(b[8*i +: 8]), .op(op[4*i +: 4]), .q(q[8*i +: 8]), .v(v[i]));
  end endgenerate
endmodule
