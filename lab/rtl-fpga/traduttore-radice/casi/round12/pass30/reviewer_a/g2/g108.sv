module g108(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd31;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [5:2] v0;
  logic [5:2] v1;
  logic [5:2] v2;
    always @(posedge clk) begin v0[3'(g * 2)] <= d[0] ^ e; if (4'd3 < 4) v1[4'd3] <= d[0] ^ e; v2[(g > 1) ? g : g + 3] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
