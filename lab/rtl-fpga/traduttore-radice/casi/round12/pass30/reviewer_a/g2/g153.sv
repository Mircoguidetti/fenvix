module g153(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd13;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0] v0;
  logic [5:0] v1;
  logic [7:2] v2;
    always @(posedge clk) begin v0[L] <= d[0] ^ e; end
    always @(posedge clk) begin if (g * 3 < 6) v1[g * 3 +: 2] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin if (e) v2[fn(g)] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
