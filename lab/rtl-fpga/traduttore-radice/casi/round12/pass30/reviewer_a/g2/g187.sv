module g187(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd8576;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction

  genvar g; generate for (g = 4; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 6;
  struct packed {logic [2:0] h; logic [4:0] p; logic [1:0] t;} v0;
  logic [4:0][1:0] v1;
  logic [6:2] v2;
    always @(posedge clk) begin if (g < 4) v0.p[3'(g * 2)] <= d[g]; if (4 - g < 5) v1[4 - g] <= {e, d[0] ^ e}; if (3'(g * 2) < 5) v2[3'(g * 2)] <= e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
