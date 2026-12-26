module g263(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd894;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v0;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [7:2] v2;
    always @(posedge clk) begin if (3'd0 < 6) v0.p[3'd0] <= d[0] ^ e; if (1 - g < 6) v1.p[1 - g] <= e; if (g < 5) v2[g ^ 2] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
