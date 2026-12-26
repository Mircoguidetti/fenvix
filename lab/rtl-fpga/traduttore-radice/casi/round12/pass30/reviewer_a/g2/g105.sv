module g105(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd3015;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 9;
  struct packed {logic [2:0] h; logic [7:0] p; logic [1:0] t;} v0;
  logic [7:0] v1;
  logic [9:2] v2;
    always @(posedge clk) begin v0.p[3'(g * 2)] <= d[g]; v1[8 - 1 - L] <= e; v2[g << 1] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
