module g148(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd47;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [7:2] v0;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [5:0] v2;
    always @(posedge clk) begin if (5 - g < 6) v0[5 - g] <= d[0] ^ e; if ((g > 1) ? g : g + 5 < 6) v1.p[(g > 1) ? g : g + 5] <= e; if (e) v2[fn(g)] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
