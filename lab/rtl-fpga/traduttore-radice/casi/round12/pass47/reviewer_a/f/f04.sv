interface st_if #(parameter W = 8); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); function automatic logic go(); return v & r; endfunction endinterface
module skid #(parameter W = 8) (input clk, rst_n, st_if.s i, st_if.m o); logic f; logic [W-1:0] h; assign i.r = !f; assign o.v = i.v | f; assign o.d = f ? h : i.d;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) f <= 0; else if (i.go() && !o.r) begin f <= 1; h <= i.d; end else if (o.r) f <= 0; endmodule
module t(input clk, rst_n, input [2:0] iv, input [2:0][11:0] id, output [2:0] ir, output [2:0] ov, output [2:0][11:0] od, input [2:0] orr);
st_if #(12) a[3](), b[3](), c[3]();
for (genvar k = 0; k < 3; k++) begin assign a[k].v = iv[k], a[k].d = id[k], ir[k] = a[k].r, ov[k] = c[k].v, od[k] = c[k].d, c[k].r = orr[k]; end
skid #(12) u[3](.clk, .rst_n, .i(a), .o(b)); skid #(12) w[3](.clk, .rst_n, .i(b), .o(c));
endmodule
