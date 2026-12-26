module c #(parameter signed [7:0] TRIM = 0, parameter [7:0] BASE = 8'd40)(input [7:0] d, output [7:0] o);
  generate if (BASE + $signed(TRIM >>> 1) < 8'd40) begin assign o = d + 8'd1; end else begin assign o = d; end endgenerate
endmodule
module t(input clk, input [7:0] d, output [7:0] o, p); c #(.TRIM(-8'sd6)) u(d, o); c #(.TRIM(8'sd6)) v(d, p); endmodule
