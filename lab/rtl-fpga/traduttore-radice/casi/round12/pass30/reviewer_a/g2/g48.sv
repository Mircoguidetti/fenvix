module g48(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd1085;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0] v0;
  logic [9:2] v1;
  logic [7:0] v2;
    always @(posedge clk) begin if (e) v0[1 - g +: 2] <= {e, e}; end
    always @(posedge clk) begin if (e) v1[7 - g] <= d[g]; end
    always @(posedge clk) begin if ((g > 1) ? g : g + 7 < 8) v2[(g > 1) ? g : g + 7] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
