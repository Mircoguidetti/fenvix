interface b_if; logic [63:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module st(input logic clk, rst_n, b_if.s i, b_if.m o);
  assign i.r = o.r | ~o.v; always_ff @(posedge clk or negedge rst_n) if (!rst_n) o.v <= 0; else if (i.r) o.v <= i.v;
  always_ff @(posedge clk) if (i.r && i.v) o.d <= i.d;
endmodule
module t(input logic clk, rst_n, input logic fill, clean, input logic [7:0] fa, ca, ra, output logic dq, input logic [63:0] d, input logic v, output logic r, output logic [63:0] q, output logic qv, input logic qr);
  logic [255:0] dirty;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) dirty <= '0; else begin if (clean) dirty[ca] <= 1'b0; if (fill) dirty[fa] <= 1'b1; end
  always_ff @(posedge clk) dq <= dirty[ra];
  b_if l [4](); assign l[0].d = d; assign l[0].v = v; assign r = l[0].r; assign q = l[3].d; assign qv = l[3].v; assign l[3].r = qr;
  for (genvar i=0;i<3;i++) st s(.clk, .rst_n, .i(l[i]), .o(l[i+1]));
endmodule
