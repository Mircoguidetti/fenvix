// systolic array 3x3 with interface links
interface link #(int W=8); logic v; logic signed [W-1:0] d; modport src(output v, d); modport snk(input v, d); endinterface
module pe(input logic clk, rst_n, clr, link.snk l, link.snk t, link.src r, link.src b, output logic signed [19:0] acc);
  logic signed [19:0] n; assign n = (l.v && t.v) ? acc + l.d * t.d : acc;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= '0; else if (clr) acc <= (l.v&&t.v) ? 20'(l.d*t.d) : '0; else if (!(^n[19:18])) acc <= n; else acc <= n[19] ? -20'sh40000 : 20'sh3ffff;
  always_ff @(posedge clk) begin r.v <= l.v & rst_n; r.d <= l.d; b.v <= t.v & rst_n; b.d <= t.d; end
endmodule
module t(input logic clk, rst_n, clr, input logic [2:0] lv, tv, input logic signed [2:0][7:0] ld, td, output logic signed [2:0][2:0][19:0] o);
  link h[12](); link v[12]();
  for (genvar i=0;i<3;i++) begin assign h[i*4].v = lv[i]; assign h[i*4].d = ld[i]; assign v[i*4].v = tv[i]; assign v[i*4].d = td[i];
    for (genvar j=0;j<3;j++) pe u(.clk, .rst_n, .clr, .l(h[i*4+j]), .r(h[i*4+j+1]), .t(v[j*4+i]), .b(v[j*4+i+1]), .acc(o[i][j])); end
endmodule
