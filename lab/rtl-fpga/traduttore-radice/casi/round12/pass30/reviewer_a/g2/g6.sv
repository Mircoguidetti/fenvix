module g6(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd41;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0][1:0] v0;
  logic [7:0][1:0] v1;
  logic [7:0] v2;
    always @(posedge clk) begin if (g + 0 < 8) v0[g + 0] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin if (fn(g) < 8) v1[fn(g)] <= {e, d[g]}; end
    always @(posedge clk) begin v2[1 - g] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
