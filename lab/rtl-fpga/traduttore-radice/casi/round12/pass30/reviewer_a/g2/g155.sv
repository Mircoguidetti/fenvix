module g155(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd2263;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [9:2] v0;
  logic [7:0] v1;
  logic [9:2] v2;
    always @(posedge clk) begin v0[3'd0] <= d[0] ^ e; v1[(g > 1) ? g : g + 7 +: 2] <= {e, d[g]}; if (g < 7) v2[g << 1] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
