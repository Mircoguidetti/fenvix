// systolic with array of instances & interfaces
interface pe_if #(parameter W = 8) (input logic clk); logic signed [W-1:0] a; logic signed [W-1:0] w; logic v; modport src(output a, w, v); modport dst(input a, w, v); endinterface
module pe(input clk, rst_n, clr, pe_if.dst i, pe_if.src o, output logic signed [23:0] acc);
 logic signed [15:0] p; assign p = i.a * i.w;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= 0; o.a <= 0; o.w <= 0; o.v <= 0; end else begin
  o.a <= i.a; o.w <= i.w; o.v <= i.v; if (clr) acc <= i.v ? 24'(p) : '0; else if (i.v) begin automatic logic signed [24:0] s = acc + p; acc <= s > 25'sh7fffff ? 24'sh7fffff : s < -25'sh800000 ? 24'sh800000 : s[23:0]; end end
endmodule
module a02(input clk, rst_n, clr, v, input [3:0][7:0] a, input signed [7:0] w, output logic [3:0][23:0] acc);
 pe_if #(8) l[5](clk);
 assign l[0].a = a[0] , l[0].w = w, l[0].v = v;
 for (genvar i = 0; i < 4; i++) begin : g pe u(.clk, .rst_n, .clr, .i(l[i]), .o(l[i+1]), .acc(acc[i])); end
endmodule
