interface st_if (input logic clk); logic v, r; logic [31:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module stage(input clk, rst, st_if.s i, st_if.m o); logic f; logic [31:0] q; assign i.r = !f | o.r; assign o.v = f; assign o.d = q;
always_ff @(posedge clk) if (rst) f <= 0; else if (i.r) begin f <= i.v; q <= i.d; end endmodule
module n2(input clk, rst, v, r, input [31:0] d, c, output ov, ir, output logic [31:0] od, output logic [7:0] err);
st_if s[3](clk); assign s[0].v=v; assign s[0].d=d; assign ir=s[0].r; assign ov=s[2].v; assign od=s[2].d; assign s[2].r=r;
for (genvar i=0;i<2;i++) stage u(clk, rst, s[i], s[i+1]);
always_ff @(posedge clk) if (rst) err <= 0; else if (ov && od == (c ^ {c[15:0], c[31:16]}) + 32'h1357) err <= err + 1;
endmodule
