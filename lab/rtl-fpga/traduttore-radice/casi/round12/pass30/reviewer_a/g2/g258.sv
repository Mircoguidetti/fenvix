module g258(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd346;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 4;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v0;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v1;
  logic [2:0] v2;
    always @(posedge clk) begin v0.p[g << 1] <= d[0] ^ e; v1.p[2 - g] <= d[0] ^ e; if (4'd9 < 3) v2[4'd9 +: 2] <= {e, e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
