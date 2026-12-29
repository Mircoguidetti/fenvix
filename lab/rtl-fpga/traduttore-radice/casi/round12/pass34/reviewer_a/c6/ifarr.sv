interface b_if(input clk); logic [3:0] d; logic v; function automatic logic [3:0] inv(); return ~d; endfunction modport src(output d, v, input clk); modport dst(input d, v, clk, import inv); endinterface
module p(b_if.src b, input [3:0] x); always_ff @(posedge b.clk) begin b.d <= x; b.v <= ^x; end endmodule
module c(b_if.dst b, output logic [3:0] y); always_ff @(posedge b.clk) if (b.v) y <= b.inv(); endmodule
module t(input clk, input [3:0] x [2], output [3:0] y [2]); b_if b[2](clk); for (genvar i=0;i<2;i++) begin p pp(b[i], x[i]); c cc(.b(b[i]), .y(y[i])); end endmodule
