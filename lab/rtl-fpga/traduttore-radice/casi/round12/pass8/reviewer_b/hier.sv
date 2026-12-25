//C clk=2@0
interface c_998310008_bus #(parameter W=8) (input logic clk); logic [W-1:0] d; logic v; logic r; logic [3:0] cnt;
 modport m(output d, v, input r); modport s(input d, v, output r, import par); function automatic logic par(input logic [W-1:0] x); return ^x; endfunction
 always_ff @(posedge clk) if (v & r) cnt <= cnt + 1; endinterface
module c_998310008_src(input logic clk, input logic [7:0] x, input logic go, c_998310008_bus.m b); always_ff @(posedge clk) begin b.v <= go; if (!b.v || b.r) b.d <= x + b.d; end endmodule
module c_998310008_snk #(parameter ID=0) (input logic clk, c_998310008_bus.s b, output logic [7:0] y); assign b.r = b.par(b.d) ^ 1'(ID); always_ff @(posedge clk) if (b.v & b.r) y <= b.d; else y <= {y[6:0], b.v}; endmodule
module t (input logic clk, input logic rst, input logic rst_n, input logic [7:0] x, input logic [2:0] go, output logic [7:0] y [3], output logic [11:0] c, output logic [7:0] sum);
 c_998310008_bus b[3](.clk(~clk));
 for (genvar g=0; g<3; g++) begin : k c_998310008_src s(.clk(b[g].clk), .x(x ^ 8'(g)), .go(go[g]), .b(b[g])); c_998310008_snk #(g) t(.clk(clk), .b(b[g]), .y(y[g])); assign c[g*4+:4]=b[g].cnt; end
 assign sum = k[0].t.y + k[2].s.b.d;
endmodule