module g9(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd359;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
  logic [1:0] v0 [6];
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [5:0] v2;
    always @(posedge clk) begin if (g < 5) v0[(g > 1) ? g : g + 5] <= {e, d[g]}; end
    always @(posedge clk) begin v1.p[3'(g * 2)] <= e; end
    always @(posedge clk) begin v2[L +: 2] <= {e, d[g]}; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5]};
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
