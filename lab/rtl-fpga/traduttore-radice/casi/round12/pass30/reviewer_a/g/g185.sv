module g185(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd243;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0] v0;
  logic [2:0][1:0] v1;
  logic [4:2] v2;
  genvar g; generate for (g = 2; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (L + 1 < 3) v0[L + 1 +: 2] <= {e, d[0] ^ e}; v1[3 - 1 - L] <= {e, e}; if (g < 2) v2[3'(g * 2)] <= e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
