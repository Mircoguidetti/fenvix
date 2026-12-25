interface bus(input clk); logic v, r; logic [7:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module skid(input clk, rst, bus.s i, bus.m o); logic f; logic [7:0] b; assign i.r = !f, o.v = f | i.v, o.d = f ? b : i.d;
 always_ff @(posedge clk) if (rst) f <= 0; else if (i.v && i.r && !o.r) begin f <= 1; b <= i.d; end else if (o.r) f <= 0; endmodule
module w4(input clk, rst, v, r, input [7:0] d, output ov, or_, output [7:0] od); bus b [4](clk); assign b[0].v = v, b[0].d = d, or_ = b[0].r, ov = b[3].v, od = b[3].d, b[3].r = r;
 for (genvar g=0;g<3;g++) skid s(clk, rst, b[g], b[g+1]); endmodule
