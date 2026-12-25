interface bus #(parameter W=8)(input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r, clk); modport s(input v, d, clk, output r); endinterface
module stage #(parameter W=8, parameter K=1)(bus.s i, bus.m o, input rst_n);
 logic full; logic [W-1:0] q; assign i.r = !full | o.r; assign o.v = full; assign o.d = q;
 always_ff @(posedge i.clk or negedge rst_n) if (!rst_n) begin full <= 0; q <= 0; end else if (i.r) begin full <= i.v; if (i.v) q <= (i.d << K) ^ (i.d >>> 1) + W'(K); end
endmodule
module b2(input clk, rst_n, v, r, input [11:0] d, output ov, ir, output [11:0] od);
 bus #(12) b[4](clk);
 assign b[0].v = v; assign b[0].d = d; assign ir = b[0].r; assign ov = b[3].v; assign od = b[3].d; assign b[3].r = r;
 for (genvar g=0; g<3; g++) stage #(12, g) s(.i(b[g]), .o(b[g+1]), .rst_n);
endmodule
