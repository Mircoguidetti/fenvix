module g93(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd3969;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0] v0;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin if (g < 5) v0[g * 1] <= d[g]; v1.p[6 - 1 - L] <= d[g]; v2.p[g * 2] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
