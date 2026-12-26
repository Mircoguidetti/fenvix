module g257(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd22051;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 6;
  logic [4:0] v0;
  logic [6:2] v1;
  logic [4:0] v2;
    always @(posedge clk) begin if (L + 1 < 5) v0[L + 1] <= d[0] ^ e; end
    always @(posedge clk) begin v1[-g] <= e; end
    always @(posedge clk) begin if (g < 4) v2[g] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
