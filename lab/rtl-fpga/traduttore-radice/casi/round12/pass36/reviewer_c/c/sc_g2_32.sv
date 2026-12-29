// array of instances with interfaces between PEs
interface pe_if; logic signed [7:0] d; logic v; logic signed [23:0] s; modport o(output d, v, s); modport i(input d, v, s); endinterface
module ipe(input logic clk, rst_n, pe_if.i west, pe_if.o east, pe_if.i north, pe_if.o south);
  logic signed [7:0] w; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; {east.d, east.v, east.s} <= '0; {south.d, south.v, south.s} <= '0; end
   else begin east.d <= west.d; east.v <= west.v; east.s <= west.s + 1; if (north.v) w <= north.d; south.d <= w; south.v <= north.v; if (west.v) south.s <= north.s + west.d * w; end
endmodule
module g2 #(parameter int N = 32)(input logic clk, rst_n, input logic [N-1:0] v, input logic signed [N-1:0][7:0] a, w, input logic lw, output logic signed [N-1:0][23:0] y, z);
  pe_if h [N*(N+1)](); pe_if k [(N+1)*N]();
  for (genvar i=0;i<N;i++) begin : r assign h[i*(N+1)].d = a[i]; assign h[i*(N+1)].v = v[i]; assign h[i*(N+1)].s = 0; assign k[i].d = w[i]; assign k[i].v = lw; assign k[i].s = 0; assign y[i] = k[N*N+i].s; assign z[i] = h[i*(N+1)+N].s;
    for (genvar j=0;j<N;j++) begin : c ipe p(.clk, .rst_n, .west(h[i*(N+1)+j]), .east(h[i*(N+1)+j+1]), .north(k[i*N+j]), .south(k[(i+1)*N+j])); end end
endmodule
