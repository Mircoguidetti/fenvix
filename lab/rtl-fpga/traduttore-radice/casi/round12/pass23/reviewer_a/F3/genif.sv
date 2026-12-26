//# genif
module c #(parameter signed [7:0] OFFSET = 0, parameter [31:0] BASE = 32'd256)(input [7:0] d, output [7:0] o);
  generate if (BASE + 32'(OFFSET / 2) < 32'd256) begin assign o = d + 8'd1; end else begin assign o = d; end endgenerate
endmodule
module t(input clk, input [7:0] d, output [7:0] o, p); c #(.OFFSET(-8'sd10)) u(d, o); c #(.OFFSET(8'sd10)) v(d, p); endmodule
